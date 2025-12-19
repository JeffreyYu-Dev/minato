
#include <QSet>
#include <appState.h>
#include <calendarController.h>
#include <config.h>
#include <conflictDetector.h>

namespace {

QString getApiBase() { return Config::getApiUrl() + "/api/"; }

QString toIsoString(const QDateTime &dateTime) {
  if (!dateTime.isValid()) {
    return {};
  }
  // Convert to UTC and format as ISO 8601 with milliseconds and 'Z' timezone
  // indicator Format: "2025-12-10T20:00:00.000Z"
  QDateTime utcDateTime = dateTime.toUTC();
  QString isoString = utcDateTime.toString("yyyy-MM-ddTHH:mm:ss.zzzZ");
  qDebug() << "toIsoString: Input:" << dateTime << "UTC:" << utcDateTime
           << "Output:" << isoString;
  return isoString;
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

  // Connect to AppState to automatically load tasks/events when calendars
  // change
  connect(AppState::instance(), &AppState::sidebarCalendarsChanged, this,
          [this]() { loadSelectedCalendarData(); });

  // Connect to selectedCalendarChanged to reload data when selection changes
  connect(AppState::instance(), &AppState::selectedCalendarChanged, this,
          [this]() { loadSelectedCalendarData(); });

  // Load data if calendars are already available (e.g., on auto-login)
  QVariantList calendars = AppState::instance()->getSidebarCalendars();
  if (!calendars.isEmpty()) {
    loadSelectedCalendarData();
  }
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

void CalendarController::createCalendar(QString name, QString colour) {
  QJsonObject json;
  json["title"] = name;
  json["colour"] = colour;

  QJsonDocument doc(json);
  QByteArray data = doc.toJson();

  QString url = Config::getApiUrl() + "/api/group";

  // Disconnect any previous connections to avoid multiple handlers
  disconnect(&HTTP::getInstance(), &HTTP::postRequestFinished, this, nullptr);

  connect(
      &HTTP::getInstance(), &HTTP::postRequestFinished, this,
      [this](const QVariantMap &response, int statusCode) {
        bool success = response.value("success").toBool() && statusCode == 200;

        // Check if response includes updated calendars list
        if (success && response.contains("calendars")) {
          QVariantList calendars = response["calendars"].toList();
          AppState::instance()->setSidebarCalendars(calendars);
        } else if (success) {
          // If successful but no calendars in response, refresh them
          refreshCalendars();
        }

        emit createCalendarSuccess(success);
      },
      Qt::SingleShotConnection);

  HTTP::getInstance().makeAuthorizedPOST(url, data);
}

void CalendarController::joinGroup(QString groupCode) {
  QJsonObject json;
  json["code"] = groupCode;

  QJsonDocument doc(json);
  QByteArray data = doc.toJson();

  QString url = Config::getApiUrl() + "/api/group/join";

  // Disconnect any previous connections to avoid multiple handlers
  disconnect(&HTTP::getInstance(), &HTTP::postRequestFinished, this, nullptr);

  connect(
      &HTTP::getInstance(), &HTTP::postRequestFinished, this,
      [this](const QVariantMap &response, int statusCode) {
        bool success = response.value("success").toBool() && statusCode == 200;

        // Check if response includes updated calendars list
        if (success && response.contains("calendars")) {
          QVariantList calendars = response["calendars"].toList();
          AppState::instance()->setSidebarCalendars(calendars);
        } else if (success) {
          // If successful but no calendars in response, refresh them
          refreshCalendars();
        }

        emit joinGroupSuccess(success);
      },
      Qt::SingleShotConnection);

  HTTP::getInstance().makeAuthorizedPOST(url, data);
}

void CalendarController::leaveGroup(QString calendarId) {
  QString url =
      Config::getApiUrl() + "/api/group/leave?calendarId=" + calendarId;

  // Disconnect any previous connections
  disconnect(&HTTP::getInstance(), &HTTP::deleteRequestFinished, this, nullptr);

  connect(
      &HTTP::getInstance(), &HTTP::deleteRequestFinished, this,
      [this](const QVariantMap &response, int statusCode) {
        bool success = response.value("success").toBool() && statusCode == 200;

        // Check if response includes updated calendars list
        if (success && response.contains("calendars")) {
          QVariantList calendars = response["calendars"].toList();
          AppState::instance()->setSidebarCalendars(calendars);
        } else if (success) {
          // If successful but no calendars in response, refresh them
          refreshCalendars();
        }

        emit leaveGroupSuccess(success);
      },
      Qt::SingleShotConnection);

  HTTP::getInstance().makeAuthorizedDELETE(url);
}

void CalendarController::refreshCalendars() {
  QString refreshToken = Config::getRefreshToken();

  if (refreshToken.isEmpty()) {
    qDebug() << "No refresh token found. Cannot refresh calendars.";
    return;
  }

  QString url = Config::getApiUrl() + "/auth/token/" + refreshToken + "/valid";

  // Disconnect any previous connections
  disconnect(&HTTP::getInstance(), &HTTP::getRequestFinished, this, nullptr);

  connect(
      &HTTP::getInstance(), &HTTP::getRequestFinished, this,
      [this](const QVariantMap &response, int statusCode) {
        if (response.contains("calendars")) {
          QVariantList calendars = response["calendars"].toList();
          AppState::instance()->setSidebarCalendars(calendars);
          emit calendarsRefreshed();
        }
      },
      Qt::SingleShotConnection);

  HTTP::getInstance().GET(url);
}

void CalendarController::updateGroupMemberPermission(QString calendarId,
                                                     QString memberId,
                                                     QString permission) {
  QJsonObject json;
  json["permission"] = permission;

  QJsonDocument doc(json);
  QByteArray data = doc.toJson();

  QString url = Config::getApiUrl() +
                "/api/group/member?calendarId=" + calendarId +
                "&memberId=" + memberId;

  // Disconnect any previous connections
  disconnect(&HTTP::getInstance(), &HTTP::patchRequestFinished, this, nullptr);

  connect(
      &HTTP::getInstance(), &HTTP::patchRequestFinished, this,
      [this](const QVariantMap &response, int statusCode) {
        bool success = response.value("success").toBool() && statusCode == 200;

        // If successful, refresh calendars to get updated member permissions
        if (success) {
          refreshCalendars();
        }

        emit updateMemberPermissionSuccess(success);
      },
      Qt::SingleShotConnection);

  HTTP::getInstance().makeAuthorizedPATCH(url, data);
}

void CalendarController::createCategory(QString calendarId, QString name,
                                        QString colour) {
  QJsonObject json;
  json["title"] = name;
  json["colour"] = colour;

  QJsonDocument doc(json);
  QByteArray data = doc.toJson();

  QString url =
      Config::getApiUrl() + "/api/calendar/category?calendarId=" + calendarId;

  // Disconnect any previous connections to avoid multiple handlers
  disconnect(&HTTP::getInstance(), &HTTP::postRequestFinished, this, nullptr);

  connect(
      &HTTP::getInstance(), &HTTP::postRequestFinished, this,
      [this](const QVariantMap &response, int statusCode) {
        bool success = response.value("success").toBool() && statusCode == 200;
        emit createCategorySuccess(success);
      },
      Qt::SingleShotConnection);

  HTTP::getInstance().makeAuthorizedPOST(url, data);
}

void CalendarController::renameCategory(QString calendarId, QString categoryId,
                                        QString newName) {
  QJsonObject json;
  json["title"] = newName;

  QJsonDocument doc(json);
  QByteArray data = doc.toJson();

  QString url = Config::getApiUrl() +
                "/api/calendar/category?calendarId=" + calendarId +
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

  QString url = Config::getApiUrl() +
                "/api/calendar/category?calendarId=" + calendarId +
                "&categoryId=" + categoryId;

  HTTP::getInstance().makeAuthorizedPATCH(url, data);

  connect(&HTTP::getInstance(), &HTTP::patchRequestFinished, this,
          [this](const QVariantMap &response, int statusCode) {
            emit updateCategoryColourSuccess(
                response.value("success").toBool());
          });
}

void CalendarController::updateCalendarColour(QString calendarId,
                                              QString newColour) {
  QJsonObject json;
  json["colour"] = newColour;

  QJsonDocument doc(json);
  QByteArray data = doc.toJson();

  QString url = Config::getApiUrl() + "/api/group?calendarId=" + calendarId;

  // Disconnect any previous connections
  disconnect(&HTTP::getInstance(), &HTTP::patchRequestFinished, this, nullptr);

  connect(
      &HTTP::getInstance(), &HTTP::patchRequestFinished, this,
      [this](const QVariantMap &response, int statusCode) {
        bool success = response.value("success").toBool() && statusCode == 200;

        // Check if response includes updated calendars list
        if (success && response.contains("calendars")) {
          QVariantList calendars = response["calendars"].toList();
          AppState::instance()->setSidebarCalendars(calendars);
        } else if (success) {
          // If successful but no calendars in response, refresh them
          refreshCalendars();
        }

        emit updateCalendarColourSuccess(success);
      },
      Qt::SingleShotConnection);

  HTTP::getInstance().makeAuthorizedPATCH(url, data);
}

void CalendarController::deleteCategory(QString calendarId,
                                        QString categoryId) {
  QString url = Config::getApiUrl() +
                "/api/calendar/category?calendarId=" + calendarId +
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
  observeEvent(event);

  m_events.append(event);
  emit eventsChanged();
  sendEventCreated(event);
  return event;
}

Event *CalendarController::addEventWithTimestamps(
    const QString &title, const QString &description, const QString &location,
    const QVariantList &timestampPairs, const QString &categoryId,
    const QString &categoryName, const QString &dueDate) {
  QList<Timestamp> timestamps;
  QDateTime firstStartDateTime;
  QDateTime firstEndDateTime;

  // Convert QVariantList to QList<Timestamp>
  for (const QVariant &variant : timestampPairs) {
    if (!variant.isValid()) {
      continue;
    }

    QVariantMap pair = variant.toMap();
    if (pair.isEmpty()) {
      continue;
    }

    QVariant startVariant = pair.value("start");
    QVariant endVariant = pair.value("end");

    QDateTime startDateTime;
    QDateTime endDateTime;

    // Handle JavaScript Date objects (which come as QVariant with QDateTime)
    // and string representations
    qDebug() << "Processing timestamp pair - startVariant type:"
             << startVariant.type() << "canConvert<QDateTime>:"
             << startVariant.canConvert<QDateTime>();

    if (startVariant.canConvert<QDateTime>()) {
      startDateTime = startVariant.toDateTime();
      qDebug() << "Converted startDateTime via canConvert:" << startDateTime;
    } else if (startVariant.type() == QVariant::DateTime) {
      startDateTime = startVariant.toDateTime();
      qDebug() << "Converted startDateTime via DateTime type:" << startDateTime;
    } else if (startVariant.type() == QVariant::String) {
      startDateTime =
          QDateTime::fromString(startVariant.toString(), Qt::ISODate);
      qDebug() << "Converted startDateTime via String:" << startDateTime;
    } else if (startVariant.type() == QVariant::Double) {
      // Handle JavaScript Date.getTime() - milliseconds since epoch
      qint64 ms = static_cast<qint64>(startVariant.toDouble());
      startDateTime = QDateTime::fromMSecsSinceEpoch(ms);
      qDebug() << "Converted startDateTime via Double (ms):" << startDateTime;
    } else {
      qWarning() << "Could not convert startVariant, type:"
                 << startVariant.type();
    }

    if (endVariant.canConvert<QDateTime>()) {
      endDateTime = endVariant.toDateTime();
    } else if (endVariant.type() == QVariant::DateTime) {
      endDateTime = endVariant.toDateTime();
    } else if (endVariant.type() == QVariant::String) {
      endDateTime = QDateTime::fromString(endVariant.toString(), Qt::ISODate);
    } else if (endVariant.type() == QVariant::Double) {
      // Handle JavaScript Date.getTime() - milliseconds since epoch
      qint64 ms = static_cast<qint64>(endVariant.toDouble());
      endDateTime = QDateTime::fromMSecsSinceEpoch(ms);
    } else {
      qWarning() << "Could not convert endVariant, type:" << endVariant.type();
    }

    qDebug() << "Final startDateTime:" << startDateTime
             << "endDateTime:" << endDateTime;

    if (startDateTime.isValid() && endDateTime.isValid() &&
        startDateTime <= endDateTime) {
      timestamps.append(Timestamp(startDateTime, endDateTime));
      if (timestamps.size() == 1) {
        firstStartDateTime = startDateTime;
        firstEndDateTime = endDateTime;
      }
    }
  }

  // Debug: ensure we have all timestamps
  qDebug() << "addEventWithTimestamps: Processing" << timestampPairs.size()
           << "timestamp pairs, created" << timestamps.size() << "timestamps";

  if (timestamps.size() != timestampPairs.size()) {
    qWarning()
        << "Warning: Not all timestamp pairs were converted successfully!";
    qWarning() << "Expected" << timestampPairs.size() << "but got"
               << timestamps.size();
  }

  if (timestamps.isEmpty()) {
    qWarning() << "Error: No valid timestamps were created!";
    return nullptr;
  }

  // Use first timestamp for backward compatibility with date/startHour/endHour
  QDate date =
      firstStartDateTime.isValid() ? firstStartDateTime.date() : QDate();
  double startHour = hourFromDateTime(firstStartDateTime);
  double endHour = hourFromDateTime(firstEndDateTime);

  Event *event =
      new Event(title, description, location, timestamps, date, startHour,
                endHour, categoryId, categoryName, dueDate, this);
  event->setProperty("id", QUuid::createUuid().toString(QUuid::WithoutBraces));
  observeEvent(event);

  // Debug: Verify all timestamps were added to the event
  qDebug() << "Event created with" << event->timestamps().size()
           << "timestamps";
  for (int i = 0; i < event->timestamps().size(); ++i) {
    const Timestamp &ts = event->timestamps().at(i);
    qDebug() << "  Timestamp" << i << ":" << ts.startDate() << "to"
             << ts.endDate();
  }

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

QVariantList CalendarController::getConflicts() const {
  ConflictDetector detector;

  // Get all calendars from AppState
  QVariantList allCalendars = AppState::instance()->getSidebarCalendars();

  // Collect all events from all calendars
  // We'll create temporary Event objects without adding them to m_events
  QVariantList allEvents;
  QList<Event *> temporaryEvents; // Keep track for cleanup

  CalendarController *nonConstThis = const_cast<CalendarController *>(this);

  // First, add all existing events from m_events
  for (Event *event : nonConstThis->m_events) {
    if (event) {
      allEvents.append(QVariant::fromValue(event));
    }
  }

  // Then, collect event IDs we already have to avoid duplicates
  QSet<QString> existingEventIds;
  for (Event *event : nonConstThis->m_events) {
    if (event) {
      QString eventId = event->property("id").toString();
      if (!eventId.isEmpty()) {
        existingEventIds.insert(eventId);
      }
    }
  }

  // Now load events from all calendars
  for (const QVariant &calendarVariant : allCalendars) {
    if (!calendarVariant.isValid()) {
      continue;
    }

    QVariantMap calendar = calendarVariant.toMap();
    if (calendar.isEmpty()) {
      continue;
    }

    // Get categories from calendar
    QVariantList categories = calendar.value("categories").toList();
    if (categories.isEmpty()) {
      continue;
    }

    // Iterate through categories
    for (const QVariant &categoryVariant : categories) {
      if (!categoryVariant.isValid()) {
        continue;
      }

      QVariantMap category = categoryVariant.toMap();
      if (category.isEmpty()) {
        continue;
      }

      QString categoryId = category.value("id").toString();
      QString categoryName = category.value("title").toString();

      // Load events from this category
      QVariantList events = category.value("events").toList();
      for (const QVariant &eventVariant : events) {
        if (!eventVariant.isValid()) {
          continue;
        }
        QVariantMap eventData = eventVariant.toMap();
        if (eventData.isEmpty()) {
          continue;
        }

        // Check if we already have this event
        QString eventId = eventData.value("id").toString();
        if (!eventId.isEmpty() && existingEventIds.contains(eventId)) {
          continue; // Skip if we already have this event
        }

        // Add category info to event data
        eventData["categoryId"] = categoryId;
        eventData["categoryName"] = categoryName;

        // Create event object from data (temporary, just for conflict
        // detection)
        Event *event = nonConstThis->addEventFromData(eventData, true);
        if (event) {
          allEvents.append(QVariant::fromValue(event));
          temporaryEvents.append(event);
          if (!eventId.isEmpty()) {
            existingEventIds.insert(eventId);
          }
        }
      }
    }
  }

  // Detect conflicts among all events
  QVariantList conflicts = detector.detectConflicts(allEvents);

  // Clean up temporary events: remove them from m_events and delete them
  // We need to be careful here - the conflicts list contains pointers to these
  // events But QML should keep them alive as long as they're referenced We'll
  // use deleteLater to schedule deletion after QML is done with them
  for (Event *tempEvent : temporaryEvents) {
    if (tempEvent && nonConstThis->m_events.contains(tempEvent)) {
      nonConstThis->m_events.removeAll(tempEvent);
      tempEvent->disconnect();  // Disconnect signals
      tempEvent->deleteLater(); // Schedule for deletion
    }
  }

  return conflicts;
}

void CalendarController::loadSelectedCalendarData() {
  QVariantList calendars = AppState::instance()->getSidebarCalendars();
  QString selectedCalendarId = AppState::instance()->getSelectedCalendar();

  if (calendars.isEmpty()) {
    qDebug() << "No calendars available";
    return;
  }

  // If no calendar is selected, select the first one
  if (selectedCalendarId.isEmpty() && !calendars.isEmpty()) {
    QVariantMap firstCalendar = calendars[0].toMap();
    QString firstCalendarId = firstCalendar.value("id").toString();
    if (firstCalendarId.isEmpty()) {
      firstCalendarId = firstCalendar.value("title").toString();
    }
    AppState::instance()->setSelectedCalendar(firstCalendarId);
    selectedCalendarId = firstCalendarId;
  }

  // Filter to only the selected calendar
  QVariantList selectedCalendars;
  for (const QVariant &calendarVariant : calendars) {
    if (!calendarVariant.isValid()) {
      continue;
    }

    QVariantMap calendar = calendarVariant.toMap();
    if (calendar.isEmpty()) {
      continue;
    }

    QString calendarId = calendar.value("id").toString();
    QString calendarTitle = calendar.value("title").toString();

    // Match by ID or title
    if (calendarId == selectedCalendarId ||
        calendarTitle == selectedCalendarId) {
      selectedCalendars.append(calendar);
      break;
    }
  }

  if (selectedCalendars.isEmpty()) {
    qDebug() << "Selected calendar not found, loading first calendar";
    selectedCalendars.append(calendars[0]);
  }

  loadTasksAndEventsFromCalendars(selectedCalendars);
}

void CalendarController::loadTasksAndEventsFromCalendars(
    const QVariantList &calendars) {
  qDebug() << "loadTasksAndEventsFromCalendars: Loading from"
           << calendars.size() << "calendars";

  // Clear existing tasks and events without sending delete requests
  const auto tasks = std::as_const(m_tasks);
  for (Task *task : tasks) {
    if (task) {
      task->deleteLater();
    }
  }
  m_tasks.clear();

  const auto events = std::as_const(m_events);
  for (Event *event : events) {
    if (event) {
      event->deleteLater();
    }
  }
  m_events.clear();

  // Iterate through calendars
  for (const QVariant &calendarVariant : calendars) {
    if (!calendarVariant.isValid()) {
      continue;
    }

    QVariantMap calendar = calendarVariant.toMap();
    if (calendar.isEmpty()) {
      continue;
    }

    // Get categories from calendar
    QVariantList categories = calendar.value("categories").toList();
    if (categories.isEmpty()) {
      continue;
    }

    // Iterate through categories
    for (const QVariant &categoryVariant : categories) {
      if (!categoryVariant.isValid()) {
        continue;
      }

      QVariantMap category = categoryVariant.toMap();
      if (category.isEmpty()) {
        continue;
      }

      QString categoryId = category.value("id").toString();
      QString categoryName = category.value("title").toString();

      // Load tasks from this category
      QVariantList tasks = category.value("tasks").toList();
      for (const QVariant &taskVariant : tasks) {
        if (!taskVariant.isValid()) {
          continue;
        }
        QVariantMap taskData = taskVariant.toMap();
        if (taskData.isEmpty()) {
          continue;
        }
        addTaskFromData(taskData, true);
      }

      // Load events from this category
      QVariantList events = category.value("events").toList();
      qDebug() << "Loading" << events.size() << "events from category"
               << categoryName;
      for (const QVariant &eventVariant : events) {
        if (!eventVariant.isValid()) {
          continue;
        }
        QVariantMap eventData = eventVariant.toMap();
        if (eventData.isEmpty()) {
          continue;
        }
        // Add category info to event data
        eventData["categoryId"] = categoryId;
        eventData["categoryName"] = categoryName;
        qDebug() << "Loading event:" << eventData.value("title").toString()
                 << "dueDate:" << eventData.value("dueDate").toString();
        qDebug() << "Event data keys:" << eventData.keys();
        qDebug() << "Event timestamps field:" << eventData.value("timestamps");

        // Log the full event data structure for debugging
        QJsonDocument eventDoc = QJsonDocument::fromVariant(eventData);
        qDebug() << "Full event JSON:"
                 << eventDoc.toJson(QJsonDocument::Compact);
        Event *event = addEventFromData(eventData, true);
        if (event) {
          qDebug() << "Event loaded successfully with"
                   << event->timestamps().size() << "timestamps";
          if (event->timestamps().size() > 0) {
            qDebug() << "First timestamp:"
                     << event->timestamps().first().startDate() << "to"
                     << event->timestamps().first().endDate();
          }
        }
      }
    }
  }

  qDebug() << "loadTasksAndEventsFromCalendars: Loaded" << m_tasks.size()
           << "tasks and" << m_events.size() << "events";
  emit tasksChanged();
  emit eventsChanged();
}

QString CalendarController::getEffectiveCalendarId() const {
  if (!m_activeCalendarId.isEmpty()) {
    return m_activeCalendarId;
  }
  // Fallback to AppState's selected calendar
  return AppState::instance()->getSelectedCalendar();
}

QString CalendarController::buildUrl(
    const QString &endpoint,
    const QList<QPair<QString, QString>> &queryParams) const {
  QUrl url(getApiBase() + endpoint);
  QUrlQuery query;
  const QString calendarId = getEffectiveCalendarId();
  if (!calendarId.isEmpty()) {
    query.addQueryItem(QStringLiteral("calendarId"), calendarId);
  }
  for (const auto &pair : queryParams) {
    if (!pair.first.isEmpty()) {
      query.addQueryItem(pair.first, pair.second);
    }
  }
  url.setQuery(query);
  return url.toString();
}

void CalendarController::setActiveCalendarId(const QString &calendarId) {
  m_activeCalendarId = calendarId;
}

void CalendarController::sendTaskCreated(Task *task) const {
  if (!task || getEffectiveCalendarId().isEmpty()) {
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
  if (!task || getEffectiveCalendarId().isEmpty()) {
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
  if (taskId.isEmpty() || getEffectiveCalendarId().isEmpty()) {
    return;
  }
  HTTP::getInstance().makeAuthorizedDELETE(buildUrl(
      QStringLiteral("calendar/task"), {{QStringLiteral("taskId"), taskId}}));
}

void CalendarController::sendTasksCleared() const {
  if (getEffectiveCalendarId().isEmpty()) {
    return;
  }
  HTTP::getInstance().makeAuthorizedDELETE(
      buildUrl(QStringLiteral("calendar/task")));
}

void CalendarController::sendEventCreated(Event *event) const {
  if (!event || getEffectiveCalendarId().isEmpty()) {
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
  QJsonArray timestampsArray = timestampsToJson(event->timestamps());
  payload.insert(QStringLiteral("timestamps"), timestampsArray);

  // Debug: Log what we're sending
  qDebug() << "sendEventCreated: Sending event with"
           << event->timestamps().size() << "timestamps";
  for (int i = 0; i < event->timestamps().size(); ++i) {
    const Timestamp &ts = event->timestamps().at(i);
    qDebug() << "  Timestamp" << i << "start:" << ts.startDate()
             << "end:" << ts.endDate();
    qDebug() << "  Timestamp" << i
             << "start ISO:" << toIsoString(ts.startDate())
             << "end ISO:" << toIsoString(ts.endDate());
  }
  qDebug() << "Full payload JSON:"
           << QJsonDocument(payload).toJson(QJsonDocument::Indented);

  HTTP::getInstance().makeAuthorizedPOST(
      buildUrl(QStringLiteral("calendar/event")),
      QJsonDocument(payload).toJson(QJsonDocument::Compact));
}

void CalendarController::sendEventUpdated(Event *event) const {
  if (!event || getEffectiveCalendarId().isEmpty()) {
    return;
  }

  const QString eventId = event->property("id").toString();
  if (eventId.isEmpty()) {
    return;
  }

  QJsonObject payload;
  payload.insert(QStringLiteral("title"), event->title());
  payload.insert(QStringLiteral("description"), event->description());
  payload.insert(QStringLiteral("location"), event->location());
  if (event->date().isValid()) {
    payload.insert(QStringLiteral("date"), event->date().toString(Qt::ISODate));
  } else {
    payload.insert(QStringLiteral("date"), QJsonValue());
  }
  payload.insert(QStringLiteral("startHour"), event->startHour());
  payload.insert(QStringLiteral("endHour"), event->endHour());
  if (!event->categoryId().isEmpty()) {
    payload.insert(QStringLiteral("categoryId"), event->categoryId());
  } else {
    payload.insert(QStringLiteral("categoryId"), QJsonValue());
  }
  if (!event->categoryName().isEmpty()) {
    payload.insert(QStringLiteral("categoryName"), event->categoryName());
  } else {
    payload.insert(QStringLiteral("categoryName"), QJsonValue());
  }
  if (!event->dueDate().isEmpty()) {
    payload.insert(QStringLiteral("dueDate"), event->dueDate());
  } else {
    payload.insert(QStringLiteral("dueDate"), QJsonValue());
  }
  if (!event->timestamps().isEmpty()) {
    QJsonArray timestampsArray = timestampsToJson(event->timestamps());
    payload.insert(QStringLiteral("timestamps"), timestampsArray);

    // Debug: Log what we're sending
    qDebug() << "sendEventUpdated: Sending event with"
             << event->timestamps().size() << "timestamps";
    for (int i = 0; i < event->timestamps().size(); ++i) {
      const Timestamp &ts = event->timestamps().at(i);
      qDebug() << "  Timestamp" << i << "start:" << ts.startDate()
               << "end:" << ts.endDate();
      qDebug() << "  Timestamp" << i
               << "start ISO:" << toIsoString(ts.startDate())
               << "end ISO:" << toIsoString(ts.endDate());
    }
  } else {
    payload.insert(QStringLiteral("timestamps"), QJsonValue());
  }

  qDebug() << "Full update payload JSON:"
           << QJsonDocument(payload).toJson(QJsonDocument::Indented);

  HTTP::getInstance().makeAuthorizedPATCH(
      buildUrl(QStringLiteral("calendar/event"),
               {{QStringLiteral("eventId"), eventId}}),
      QJsonDocument(payload).toJson(QJsonDocument::Compact));
}

void CalendarController::sendEventDeleted(const QString &eventId) const {
  if (eventId.isEmpty() || getEffectiveCalendarId().isEmpty()) {
    return;
  }
  HTTP::getInstance().makeAuthorizedDELETE(
      buildUrl(QStringLiteral("calendar/event"),
               {{QStringLiteral("eventId"), eventId}}));
}

void CalendarController::sendEventsCleared() const {
  if (getEffectiveCalendarId().isEmpty()) {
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

void CalendarController::observeEvent(Event *event) {
  if (!event) {
    return;
  }

  const auto updateFn = [this, event]() { sendEventUpdated(event); };

  connect(event, &Event::titleChanged, this,
          [updateFn](const QString &) { updateFn(); });
  connect(event, &Event::descriptionChanged, this,
          [updateFn](const QString &) { updateFn(); });
  connect(event, &Event::locationChanged, this,
          [updateFn](const QString &) { updateFn(); });
  connect(event, &Event::dateChanged, this,
          [updateFn](const QDate &) { updateFn(); });
  connect(event, &Event::startHourChanged, this,
          [updateFn](double) { updateFn(); });
  connect(event, &Event::endHourChanged, this,
          [updateFn](double) { updateFn(); });
  connect(event, &Event::categoryIdChanged, this,
          [updateFn](const QString &) { updateFn(); });
  connect(event, &Event::categoryNameChanged, this,
          [updateFn](const QString &) { updateFn(); });
  connect(event, &Event::dueDateChanged, this,
          [updateFn](const QString &) { updateFn(); });
  connect(event, &Event::timestampsChanged, this,
          [updateFn](const QList<Timestamp> &) { updateFn(); });
}

Task *CalendarController::addTaskFromData(const QVariantMap &taskData,
                                          bool skipSave) {
  QString title = taskData.value("title").toString();
  QString description = taskData.value("description").toString();
  QString location = taskData.value("location").toString();

  // Parse dueDate
  QDateTime dueDate;
  QVariant dueDateVariant = taskData.value("dueDate");
  if (dueDateVariant.isValid() && !dueDateVariant.isNull()) {
    if (dueDateVariant.type() == QVariant::String) {
      QString dueDateStr = dueDateVariant.toString();
      if (!dueDateStr.isEmpty()) {
        dueDate = QDateTime::fromString(dueDateStr, Qt::ISODateWithMs);
        if (!dueDate.isValid()) {
          dueDate = QDateTime::fromString(dueDateStr, Qt::ISODate);
        }
      }
    } else if (dueDateVariant.canConvert<QDateTime>()) {
      dueDate = dueDateVariant.toDateTime();
    }
  }

  // Parse timestamp
  Timestamp timestamp;
  QVariant timestampVariant = taskData.value("timestamp");
  if (timestampVariant.isValid() && !timestampVariant.isNull()) {
    QVariantMap timestampMap = timestampVariant.toMap();
    QVariant startVariant = timestampMap.value("start");
    QVariant endVariant = timestampMap.value("end");

    QDateTime startDateTime, endDateTime;

    if (startVariant.isValid() && !startVariant.isNull()) {
      if (startVariant.type() == QVariant::String) {
        QString startStr = startVariant.toString();
        if (!startStr.isEmpty()) {
          startDateTime = QDateTime::fromString(startStr, Qt::ISODateWithMs);
          if (!startDateTime.isValid()) {
            startDateTime = QDateTime::fromString(startStr, Qt::ISODate);
          }
        }
      } else if (startVariant.canConvert<QDateTime>()) {
        startDateTime = startVariant.toDateTime();
      }
    }

    if (endVariant.isValid() && !endVariant.isNull()) {
      if (endVariant.type() == QVariant::String) {
        QString endStr = endVariant.toString();
        if (!endStr.isEmpty()) {
          endDateTime = QDateTime::fromString(endStr, Qt::ISODateWithMs);
          if (!endDateTime.isValid()) {
            endDateTime = QDateTime::fromString(endStr, Qt::ISODate);
          }
        }
      } else if (endVariant.canConvert<QDateTime>()) {
        endDateTime = endVariant.toDateTime();
      }
    }

    if (startDateTime.isValid() && endDateTime.isValid()) {
      timestamp = Timestamp(startDateTime, endDateTime);
    }
  }

  Task *task = new Task(title, description, location, dueDate, timestamp, this);

  // Set ID from database
  QString taskId = taskData.value("id").toString();
  if (!taskId.isEmpty()) {
    task->setProperty("id", taskId);
  } else {
    task->setProperty("id", QUuid::createUuid().toString(QUuid::WithoutBraces));
  }

  observeTask(task);
  m_tasks.append(task);

  if (!skipSave) {
    emit tasksChanged();
    sendTaskCreated(task);
  }

  return task;
}

Event *CalendarController::addEventFromData(const QVariantMap &eventData,
                                            bool skipSave) {
  QString title = eventData.value("title").toString();
  QString description = eventData.value("description").toString();
  QString location = eventData.value("location").toString();
  QString categoryId = eventData.value("categoryId").toString();
  QString categoryName = eventData.value("categoryName").toString();
  QString dueDate = eventData.value("dueDate").toString();

  // Parse timestamps
  QList<Timestamp> timestamps;
  QVariant timestampsVariant = eventData.value("timestamps");
  bool hasValidTimestamps = false;
  if (timestampsVariant.isValid() && !timestampsVariant.isNull()) {
    QVariantList timestampsList = timestampsVariant.toList();
    qDebug() << "Found" << timestampsList.size() << "timestamps in event data";
    for (const QVariant &tsVariant : timestampsList) {
      if (!tsVariant.isValid()) {
        continue;
      }
      QVariantMap tsMap = tsVariant.toMap();
      qDebug() << "Timestamp object keys:" << tsMap.keys();

      // Check if there's a nested "timestamp" object (from Drizzle relations)
      QVariantMap nestedTimestamp;
      if (tsMap.contains("timestamp")) {
        QVariant timestampVariant = tsMap.value("timestamp");
        qDebug() << "Found timestamp field, type:" << timestampVariant.type()
                 << "isValid:" << timestampVariant.isValid()
                 << "isNull:" << timestampVariant.isNull();
        if (timestampVariant.isValid() && !timestampVariant.isNull()) {
          if (timestampVariant.canConvert<QVariantMap>()) {
            nestedTimestamp = timestampVariant.toMap();
            qDebug() << "Found nested timestamp object with keys:"
                     << nestedTimestamp.keys();
          } else {
            qDebug() << "Timestamp field exists but cannot convert to Map";
          }
        }
      } else {
        qDebug() << "No 'timestamp' field found in timestamp object";
      }

      // Try multiple possible field names for start/end
      // First check the nested timestamp object if it exists
      QVariant startVariant;
      QVariant endVariant;

      if (!nestedTimestamp.isEmpty()) {
        startVariant = nestedTimestamp.value("start");
        endVariant = nestedTimestamp.value("end");
      }

      // If not found in nested object, check top level
      if (!startVariant.isValid()) {
        startVariant = tsMap.value("start");
      }
      if (!endVariant.isValid()) {
        endVariant = tsMap.value("end");
      }

      // If not found, try alternative names
      if (!startVariant.isValid() && !nestedTimestamp.isEmpty()) {
        startVariant = nestedTimestamp.value("startDate");
      }
      if (!endVariant.isValid() && !nestedTimestamp.isEmpty()) {
        endVariant = nestedTimestamp.value("endDate");
      }
      if (!startVariant.isValid()) {
        startVariant = tsMap.value("startDate");
      }
      if (!endVariant.isValid()) {
        endVariant = tsMap.value("endDate");
      }
      if (!startVariant.isValid()) {
        startVariant = tsMap.value("startDateTime");
      }
      if (!endVariant.isValid()) {
        endVariant = tsMap.value("endDateTime");
      }

      qDebug() << "Start variant valid:" << startVariant.isValid()
               << "End variant valid:" << endVariant.isValid();

      // If timestamps don't have start/end, they're incomplete - skip them
      if (!startVariant.isValid() || !endVariant.isValid()) {
        qDebug()
            << "Timestamp missing start/end fields, skipping. Available keys:"
            << tsMap.keys();
        continue;
      }

      QDateTime startDateTime, endDateTime;

      if (startVariant.isValid() && !startVariant.isNull()) {
        if (startVariant.type() == QVariant::String) {
          QString startStr = startVariant.toString();
          if (!startStr.isEmpty()) {
            // Try parsing as full datetime first
            // Qt's ISO parsing should automatically handle 'Z' as UTC
            startDateTime = QDateTime::fromString(startStr, Qt::ISODateWithMs);
            if (!startDateTime.isValid()) {
              startDateTime = QDateTime::fromString(startStr, Qt::ISODate);
            }
            // If parsed successfully and it's in UTC, convert to local time
            if (startDateTime.isValid()) {
              if (startDateTime.timeSpec() == Qt::UTC) {
                startDateTime = startDateTime.toLocalTime();
                qDebug() << "Converted UTC start time to local:"
                         << startDateTime;
              } else if (startStr.endsWith('Z')) {
                // String has 'Z' but wasn't parsed as UTC - manually set and
                // convert
                startDateTime.setTimeSpec(Qt::UTC);
                startDateTime = startDateTime.toLocalTime();
                qDebug() << "Manually converted UTC start time to local:"
                         << startDateTime;
              }
            }
            // If still not valid, try parsing as date only (e.g., "2025-12-14")
            if (!startDateTime.isValid()) {
              QDate date = QDate::fromString(startStr, Qt::ISODate);
              if (!date.isValid()) {
                date = QDate::fromString(startStr, "yyyy-MM-dd");
              }
              if (date.isValid()) {
                // Use start of day (00:00:00) for date-only strings
                startDateTime = QDateTime(date, QTime(0, 0, 0));
              }
            }
          }
        } else if (startVariant.canConvert<QDateTime>()) {
          startDateTime = startVariant.toDateTime();
          // If it's in UTC, convert to local time
          if (startDateTime.isValid() && startDateTime.timeSpec() == Qt::UTC) {
            startDateTime = startDateTime.toLocalTime();
          }
        } else if (startVariant.canConvert<QDate>()) {
          QDate date = startVariant.toDate();
          if (date.isValid()) {
            startDateTime = QDateTime(date, QTime(0, 0, 0));
          }
        }
      }

      if (endVariant.isValid() && !endVariant.isNull()) {
        if (endVariant.type() == QVariant::String) {
          QString endStr = endVariant.toString();
          if (!endStr.isEmpty()) {
            // Try parsing as full datetime first
            // Qt's ISO parsing should automatically handle 'Z' as UTC
            endDateTime = QDateTime::fromString(endStr, Qt::ISODateWithMs);
            if (!endDateTime.isValid()) {
              endDateTime = QDateTime::fromString(endStr, Qt::ISODate);
            }
            // If parsed successfully and it's in UTC, convert to local time
            if (endDateTime.isValid()) {
              if (endDateTime.timeSpec() == Qt::UTC) {
                endDateTime = endDateTime.toLocalTime();
                qDebug() << "Converted UTC end time to local:" << endDateTime;
              } else if (endStr.endsWith('Z')) {
                // String has 'Z' but wasn't parsed as UTC - manually set and
                // convert
                endDateTime.setTimeSpec(Qt::UTC);
                endDateTime = endDateTime.toLocalTime();
                qDebug() << "Manually converted UTC end time to local:"
                         << endDateTime;
              }
            }
            // If still not valid, try parsing as date only (e.g., "2025-12-14")
            if (!endDateTime.isValid()) {
              QDate endDate = QDate::fromString(endStr, Qt::ISODate);
              if (!endDate.isValid()) {
                endDate = QDate::fromString(endStr, "yyyy-MM-dd");
              }
              if (endDate.isValid()) {
                // If start is also a date and they're the same, use 1 hour
                // duration Otherwise use end of day
                if (startDateTime.isValid() &&
                    startDateTime.date() == endDate) {
                  // Same day - use 1 hour after start
                  endDateTime = startDateTime.addSecs(3600); // 1 hour
                } else {
                  // Different day - use end of day
                  endDateTime = QDateTime(endDate, QTime(23, 59, 59));
                }
              }
            }
          }
        } else if (endVariant.canConvert<QDateTime>()) {
          endDateTime = endVariant.toDateTime();
          // If it's in UTC, convert to local time
          if (endDateTime.isValid() && endDateTime.timeSpec() == Qt::UTC) {
            endDateTime = endDateTime.toLocalTime();
          }
        } else if (endVariant.canConvert<QDate>()) {
          QDate endDate = endVariant.toDate();
          if (endDate.isValid()) {
            // If start is also a date and they're the same, use 1 hour duration
            if (startDateTime.isValid() && startDateTime.date() == endDate) {
              // Same day - use 1 hour after start
              endDateTime = startDateTime.addSecs(3600);
            } else {
              // Different day - use end of day
              endDateTime = QDateTime(endDate, QTime(23, 59, 59));
            }
          }
        }
      }

      if (startDateTime.isValid() && endDateTime.isValid()) {
        // Ensure end is after start
        if (endDateTime <= startDateTime) {
          qDebug() << "End date is before or equal to start date, adjusting "
                      "end to be "
                      "after start";
          // If end date is before or equal to start, make end 1 hour after
          // start
          endDateTime = startDateTime.addSecs(3600);
        }
        qDebug() << "Successfully parsed timestamp:" << startDateTime << "to"
                 << endDateTime;
        timestamps.append(Timestamp(startDateTime, endDateTime));
        hasValidTimestamps = true;
      } else {
        qDebug() << "Failed to parse timestamp - startDateTime valid:"
                 << startDateTime.isValid() << "value:" << startDateTime
                 << "endDateTime valid:" << endDateTime.isValid()
                 << "value:" << endDateTime;
        qDebug() << "Start variant type:" << startVariant.type()
                 << "value:" << startVariant.toString();
        qDebug() << "End variant type:" << endVariant.type()
                 << "value:" << endVariant.toString();
      }
    }
    qDebug() << "Total valid timestamps parsed:" << timestamps.size()
             << "hasValidTimestamps:" << hasValidTimestamps;
  } else {
    qDebug() << "No timestamps field found in event data or it's null";
  }

  // Parse date, startHour, endHour for backward compatibility
  QDate date;
  double startHour = 0.0;
  double endHour = 1.0; // Default to 1 hour duration

  QVariant dateVariant = eventData.value("date");
  if (dateVariant.isValid() && !dateVariant.isNull()) {
    if (dateVariant.type() == QVariant::String) {
      QString dateStr = dateVariant.toString();
      if (!dateStr.isEmpty()) {
        date = QDate::fromString(dateStr, Qt::ISODate);
      }
    } else if (dateVariant.canConvert<QDate>()) {
      date = dateVariant.toDate();
    }
  }

  // If no date but we have dueDate, use that
  if (!date.isValid() && !dueDate.isEmpty()) {
    date = QDate::fromString(dueDate, Qt::ISODate);
    if (!date.isValid()) {
      // Try other date formats
      date = QDate::fromString(dueDate, "yyyy-MM-dd");
    }
  }

  QVariant startHourVariant = eventData.value("startHour");
  if (startHourVariant.isValid() && !startHourVariant.isNull()) {
    bool ok = false;
    double dbStartHour = startHourVariant.toDouble(&ok);
    if (ok) {
      startHour = dbStartHour;
    }
  }

  QVariant endHourVariant = eventData.value("endHour");
  if (endHourVariant.isValid() && !endHourVariant.isNull()) {
    bool ok = false;
    double dbEndHour = endHourVariant.toDouble(&ok);
    if (ok) {
      endHour = dbEndHour;
    }
  }

  // If we have valid timestamps, extract date and hours from first timestamp
  if (!timestamps.isEmpty()) {
    const Timestamp &firstTs = timestamps.first();
    if (firstTs.startDate().isValid()) {
      if (!date.isValid()) {
        date = firstTs.startDate().date();
      }
      // Extract startHour and endHour from the timestamp
      const QTime startTime = firstTs.startDate().time();
      const QTime endTime = firstTs.endDate().time();
      startHour = static_cast<double>(startTime.hour()) +
                  static_cast<double>(startTime.minute()) / 60.0 +
                  static_cast<double>(startTime.second()) / 3600.0;
      endHour = static_cast<double>(endTime.hour()) +
                static_cast<double>(endTime.minute()) / 60.0 +
                static_cast<double>(endTime.second()) / 3600.0;
      qDebug() << "Extracted hours from timestamp - startHour:" << startHour
               << "endHour:" << endHour;
    }
  }

  // If we don't have valid timestamps (either empty or incomplete), create one
  // from date and hours
  if (!hasValidTimestamps && date.isValid()) {
    qDebug() << "Creating timestamp from date" << date.toString()
             << "with hours" << startHour << "to" << endHour;
    const QDateTime start(
        date, QTime(0, 0).addSecs(static_cast<int>(startHour * 3600)));
    const QDateTime end(date,
                        QTime(0, 0).addSecs(static_cast<int>(endHour * 3600)));
    timestamps.clear(); // Clear any incomplete timestamps
    timestamps.append(Timestamp(start, end));
    qDebug() << "Created timestamp:" << start << "to" << end;
  }

  // If we still don't have a date or timestamps, use today with default hours
  if (timestamps.isEmpty() && !date.isValid()) {
    qDebug() << "No date available, using today's date";
    date = QDate::currentDate();
    const QDateTime start(
        date, QTime(0, 0).addSecs(static_cast<int>(startHour * 3600)));
    const QDateTime end(date,
                        QTime(0, 0).addSecs(static_cast<int>(endHour * 3600)));
    timestamps.append(Timestamp(start, end));
  }

  // Final safety check - ensure we have at least one timestamp
  if (timestamps.isEmpty()) {
    qDebug() << "WARNING: No timestamps after all parsing attempts, creating "
                "default";
    if (!date.isValid()) {
      date = QDate::currentDate();
    }
    const QDateTime start(date, QTime(0, 0));
    const QDateTime end(date, QTime(1, 0));
    timestamps.append(Timestamp(start, end));
  }

  qDebug() << "Final event state - timestamps:" << timestamps.size()
           << "date:" << date.toString() << "startHour:" << startHour
           << "endHour:" << endHour;

  Event *event =
      new Event(title, description, location, timestamps, date, startHour,
                endHour, categoryId, categoryName, dueDate, this);

  // Set ID from database
  QString eventId = eventData.value("id").toString();
  if (!eventId.isEmpty()) {
    event->setProperty("id", eventId);
  } else {
    event->setProperty("id",
                       QUuid::createUuid().toString(QUuid::WithoutBraces));
  }

  observeEvent(event);
  m_events.append(event);

  if (!skipSave) {
    emit eventsChanged();
    sendEventCreated(event);
  }

  return event;
}
