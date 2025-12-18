
#include <calendarController.h>

namespace {

constexpr auto kApiBase = "http://localhost:3000/api/";

QString toIsoString(const QDateTime &dateTime) {
  if (!dateTime.isValid()) {
    return {};
  }
  return dateTime.toUTC().toString(Qt::ISODateWithMs);
}

QJsonObject timestampToJson(const Timestamp &timestamp) {
  QJsonObject obj;
  if (timestamp.startDate().isValid()) {
    obj.insert(QStringLiteral("start"), toIsoString(timestamp.startDate()));
  }
  if (timestamp.endDate().isValid()) {
    obj.insert(QStringLiteral("end"), toIsoString(timestamp.endDate()));
  }
  return obj;
}

QJsonArray timestampsToJson(const QList<Timestamp> &timestamps) {
  QJsonArray array;
  for (const Timestamp &timestamp : timestamps) {
    array.append(timestampToJson(timestamp));
  }
  return array;
}

} // namespace

CalendarController::CalendarController() {
  qRegisterMetaType<Task *>("Task*");
  qRegisterMetaType<Event *>("Event*");
}

CalendarController::~CalendarController() = default;

// void CalendarController::getCalendar(QString calendarId) {

//   QVariantMap headers;
//   headers["Authorization"] = "Bearer " + auth.getTokenFromCache();

//   QString url = "http://localhost:3000/api/calendar?calendarId=" +
//   calendarId;

//   HTTP::getInstance().GET(url, headers);

//   connect(&HTTP::getInstance(), &HTTP::getRequestFinished, this,
//           [this](const QVariantMap &response) { qDebug() << response; });

//   m_activeCalendarId = calendarId;
// }

void CalendarController::createCategory(QString calendarId, QString name,
                                        QString colour) {
  QJsonObject json;
  json["title"] = name;
  json["colour"] = colour;

  QJsonDocument doc(json);
  QByteArray data = doc.toJson();

  QString url =
      "http://localhost:3000/api/calendar/category?calendarId=" + calendarId;

  HTTP::getInstance().makeAuthorizedPOST(url, data);

  connect(&HTTP::getInstance(), &HTTP::postRequestFinished, this,
          [this](const QVariantMap &response) {
            if (response.value("success").toBool() == false) {
              emit createCategorySuccess(response.value("success").toBool());
            }
          });
}

void CalendarController::renameCategory(QString calendarId, QString categoryId,
                                        QString newName) {
  QJsonObject json;
  json["title"] = newName;

  QJsonDocument doc(json);
  QByteArray data = doc.toJson();

  QString url =
      "http://localhost:3000/api/calendar/category?calendarId=" + calendarId +
      "&categoryId=" + categoryId;

  HTTP::getInstance().makeAuthorizedPATCH(url, data);

  connect(&HTTP::getInstance(), &HTTP::patchRequestFinished, this,
          [this](const QVariantMap &response, int statusCode) {
            emit renameCategorySuccess(response.value("success").toBool());
          });
}

void CalendarController::updateCategoryColour(QString calendarId,
                                              QString categoryId,
                                              QString newColour) {
  QJsonObject json;
  json["colour"] = newColour;

  QJsonDocument doc(json);
  QByteArray data = doc.toJson();

  QString url =
      "http://localhost:3000/api/calendar/category?calendarId=" + calendarId +
      "&categoryId=" + categoryId;

  HTTP::getInstance().makeAuthorizedPATCH(url, data);

  connect(&HTTP::getInstance(), &HTTP::patchRequestFinished, this,
          [this](const QVariantMap &response, int statusCode) {
            emit updateCategoryColourSuccess(
                response.value("success").toBool());
          });
}

void CalendarController::deleteCategory(QString calendarId,
                                        QString categoryId) {
  QString url =
      "http://localhost:3000/api/calendar/category?calendarId=" + calendarId +
      "&categoryId=" + categoryId;

  HTTP::getInstance().makeAuthorizedDELETE(url);

  connect(&HTTP::getInstance(), &HTTP::deleteRequestFinished, this,
          [this](const QVariantMap &response, int statusCode) {
            emit deleteCategorySuccess(response.value("success").toBool());
          });
}

Task *CalendarController::addTask(const QString &title,
                                  const QString &description,
                                  const QString &location,
                                  const QDateTime &dueDate,
                                  const Timestamp &timestamp) {
  Task *task = new Task(title, description, location, dueDate, timestamp, this);
  task->setProperty("id", QUuid::createUuid().toString(QUuid::WithoutBraces));
  observeTask(task);
  m_tasks.append(task);
  emit tasksChanged();
  sendTaskCreated(task);
  return task;
}

bool CalendarController::removeTask(Task *task) {
  if (!task) {
    return false;
  }

  const int index = m_tasks.indexOf(task);
  if (index < 0) {
    return false;
  }

  const QString taskId = task->property("id").toString();

  Task *removed = m_tasks.takeAt(index);
  if (removed) {
    removed->deleteLater();
  }
  emit tasksChanged();
  sendTaskDeleted(taskId);
  return true;
}

bool CalendarController::removeTaskAt(int index) {
  return removeTask(taskAt(index));
}

void CalendarController::clearTasks() {
  if (m_tasks.isEmpty()) {
    return;
  }

  const auto tasks = std::as_const(m_tasks);
  for (Task *task : tasks) {
    if (task) {
      task->deleteLater();
    }
  }
  m_tasks.clear();
  emit tasksChanged();
  sendTasksCleared();
}

int CalendarController::taskCount() const { return m_tasks.size(); }

Task *CalendarController::taskAt(int index) const {
  if (index < 0 || index >= m_tasks.size()) {
    return nullptr;
  }
  return m_tasks.at(index);
}

namespace {

double hourFromDateTime(const QDateTime &dateTime) {
  if (!dateTime.isValid()) {
    return 0.0;
  }
  const QTime time = dateTime.time();
  return static_cast<double>(time.hour()) +
         static_cast<double>(time.minute()) / 60.0 +
         static_cast<double>(time.second()) / 3600.0;
}

} // namespace

Event *CalendarController::addEvent(
    const QString &title, const QString &description, const QString &location,
    const QDateTime &startDateTime, const QDateTime &endDateTime,
    const QString &categoryId, const QString &categoryName,
    const QString &dueDate) {
  QList<Timestamp> timestamps;
  if (startDateTime.isValid() && endDateTime.isValid()) {
    timestamps.append(Timestamp(startDateTime, endDateTime));
  }

  Event *event =
      new Event(title, description, location, timestamps, startDateTime.date(),
                hourFromDateTime(startDateTime), hourFromDateTime(endDateTime),
                categoryId, categoryName, dueDate, this);
  event->setProperty("id", QUuid::createUuid().toString(QUuid::WithoutBraces));

  m_events.append(event);
  emit eventsChanged();
  sendEventCreated(event);
  return event;
}

bool CalendarController::removeEvent(Event *event) {
  if (!event) {
    return false;
  }

  const int index = m_events.indexOf(event);
  if (index < 0) {
    return false;
  }

  const QString eventId = event->property("id").toString();

  Event *removed = m_events.takeAt(index);
  if (removed) {
    removed->deleteLater();
  }
  emit eventsChanged();
  sendEventDeleted(eventId);
  return true;
}

bool CalendarController::removeEventAt(int index) {
  return removeEvent(eventAt(index));
}

void CalendarController::clearEvents() {
  if (m_events.isEmpty()) {
    return;
  }

  const auto events = std::as_const(m_events);
  for (Event *event : events) {
    if (event) {
      event->deleteLater();
    }
  }
  m_events.clear();
  emit eventsChanged();
  sendEventsCleared();
}

int CalendarController::eventCount() const { return m_events.size(); }

Event *CalendarController::eventAt(int index) const {
  if (index < 0 || index >= m_events.size()) {
    return nullptr;
  }
  return m_events.at(index);
}

int CalendarController::indexOfEvent(Event *event) const {
  return m_events.indexOf(event);
}

QVariantList CalendarController::tasks() const {
  QVariantList list;
  list.reserve(m_tasks.size());
  for (Task *task : m_tasks) {
    list.append(QVariant::fromValue(task));
  }
  return list;
}

QVariantList CalendarController::events() const {
  QVariantList list;
  list.reserve(m_events.size());
  for (Event *event : m_events) {
    list.append(QVariant::fromValue(event));
  }
  return list;
}

QString CalendarController::buildUrl(
    const QString &endpoint,
    const QList<QPair<QString, QString>> &queryParams) const {
  QUrl url(QString::fromLatin1(kApiBase) + endpoint);
  QUrlQuery query;
  if (!m_activeCalendarId.isEmpty()) {
    query.addQueryItem(QStringLiteral("calendarId"), m_activeCalendarId);
  }
  for (const auto &pair : queryParams) {
    if (!pair.first.isEmpty()) {
      query.addQueryItem(pair.first, pair.second);
    }
  }
  url.setQuery(query);
  return url.toString();
}

void CalendarController::sendTaskCreated(Task *task) const {
  if (!task || m_activeCalendarId.isEmpty()) {
    return;
  }

  QJsonObject payload;
  payload.insert(QStringLiteral("id"), task->property("id").toString());
  payload.insert(QStringLiteral("title"), task->title());
  payload.insert(QStringLiteral("description"), task->description());
  payload.insert(QStringLiteral("location"), task->location());
  if (task->dueDate().isValid()) {
    payload.insert(QStringLiteral("dueDate"), toIsoString(task->dueDate()));
  }

  const Timestamp ts = task->timestamp();
  if (ts.startDate().isValid() || ts.endDate().isValid()) {
    payload.insert(QStringLiteral("timestamp"), timestampToJson(ts));
  }

  HTTP::getInstance().makeAuthorizedPOST(
      buildUrl(QStringLiteral("calendar/task")),
      QJsonDocument(payload).toJson(QJsonDocument::Compact));
}

void CalendarController::sendTaskUpdated(Task *task) const {
  if (!task || m_activeCalendarId.isEmpty()) {
    return;
  }

  const QString taskId = task->property("id").toString();
  if (taskId.isEmpty()) {
    return;
  }

  QJsonObject payload;
  payload.insert(QStringLiteral("title"), task->title());
  payload.insert(QStringLiteral("description"), task->description());
  payload.insert(QStringLiteral("location"), task->location());
  if (task->dueDate().isValid()) {
    payload.insert(QStringLiteral("dueDate"), toIsoString(task->dueDate()));
  } else {
    payload.insert(QStringLiteral("dueDate"), QJsonValue());
  }

  const Timestamp ts = task->timestamp();
  if (ts.startDate().isValid() || ts.endDate().isValid()) {
    payload.insert(QStringLiteral("timestamp"), timestampToJson(ts));
  } else {
    payload.insert(QStringLiteral("timestamp"), QJsonValue());
  }

  HTTP::getInstance().makeAuthorizedPATCH(
      buildUrl(QStringLiteral("calendar/task"),
               {{QStringLiteral("taskId"), taskId}}),
      QJsonDocument(payload).toJson(QJsonDocument::Compact));
}

void CalendarController::sendTaskDeleted(const QString &taskId) const {
  if (taskId.isEmpty() || m_activeCalendarId.isEmpty()) {
    return;
  }
  HTTP::getInstance().makeAuthorizedDELETE(buildUrl(
      QStringLiteral("calendar/task"), {{QStringLiteral("taskId"), taskId}}));
}

void CalendarController::sendTasksCleared() const {
  if (m_activeCalendarId.isEmpty()) {
    return;
  }
  HTTP::getInstance().makeAuthorizedDELETE(
      buildUrl(QStringLiteral("calendar/task")));
}

void CalendarController::sendEventCreated(Event *event) const {
  if (!event || m_activeCalendarId.isEmpty()) {
    return;
  }

  QJsonObject payload;
  payload.insert(QStringLiteral("id"), event->property("id").toString());
  payload.insert(QStringLiteral("title"), event->title());
  payload.insert(QStringLiteral("description"), event->description());
  payload.insert(QStringLiteral("location"), event->location());
  if (event->date().isValid()) {
    payload.insert(QStringLiteral("date"), event->date().toString(Qt::ISODate));
  }
  payload.insert(QStringLiteral("startHour"), event->startHour());
  payload.insert(QStringLiteral("endHour"), event->endHour());
  if (!event->categoryId().isEmpty()) {
    payload.insert(QStringLiteral("categoryId"), event->categoryId());
  }
  if (!event->categoryName().isEmpty()) {
    payload.insert(QStringLiteral("categoryName"), event->categoryName());
  }
  if (!event->dueDate().isEmpty()) {
    payload.insert(QStringLiteral("dueDate"), event->dueDate());
  }
  payload.insert(QStringLiteral("timestamps"),
                 timestampsToJson(event->timestamps()));

  HTTP::getInstance().makeAuthorizedPOST(
      buildUrl(QStringLiteral("calendar/event")),
      QJsonDocument(payload).toJson(QJsonDocument::Compact));
}

void CalendarController::sendEventDeleted(const QString &eventId) const {
  if (eventId.isEmpty() || m_activeCalendarId.isEmpty()) {
    return;
  }
  HTTP::getInstance().makeAuthorizedDELETE(
      buildUrl(QStringLiteral("calendar/event"),
               {{QStringLiteral("eventId"), eventId}}));
}

void CalendarController::sendEventsCleared() const {
  if (m_activeCalendarId.isEmpty()) {
    return;
  }
  HTTP::getInstance().makeAuthorizedDELETE(
      buildUrl(QStringLiteral("calendar/event")));
}

void CalendarController::observeTask(Task *task) {
  if (!task) {
    return;
  }

  const auto updateFn = [this, task]() { sendTaskUpdated(task); };

  connect(task, &Task::titleChanged, this,
          [updateFn](const QString &) { updateFn(); });
  connect(task, &Task::descriptionChanged, this,
          [updateFn](const QString &) { updateFn(); });
  connect(task, &Task::locationChanged, this,
          [updateFn](const QString &) { updateFn(); });
  connect(task, &Task::dueDateChanged, this,
          [updateFn](const QDateTime &) { updateFn(); });
  connect(task, &Task::timestampChanged, this,
          [updateFn](const Timestamp &) { updateFn(); });
}