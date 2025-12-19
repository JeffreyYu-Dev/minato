#include "event.h"

#include <QDebug>
#include <QTime>
#include <QVariantList>
#include <QVariantMap>
#include <QtGlobal>

#include <algorithm>
#include <cmath>

namespace {

double clampHour(double hour) { return std::clamp(hour, 0.0, 24.0); }

QTime timeFromHour(double hour) {
  const double clamped = clampHour(hour);
  int totalMinutes = static_cast<int>(std::round(clamped * 60.0));
  if (totalMinutes >= 24 * 60) {
    return QTime(23, 59);
  }
  const int h = totalMinutes / 60;
  const int m = totalMinutes % 60;
  return QTime(h, m);
}

} // namespace

Event::Event(QObject *parent) : QObject(parent) {}

Event::Event(const QString &title, const QString &description,
             const QString &location, const QList<Timestamp> &timestamps,
             const QDate &date, double startHour, double endHour,
             const QString &categoryId, const QString &categoryName,
             const QString &dueDate, QObject *parent)
    : QObject(parent) {
  if (isTitleValid(title)) {
    m_title = title.trimmed();
  } else {
    qWarning() << "Event constructed with invalid title";
  }

  m_description = description.trimmed();
  m_location = location.trimmed();
  m_categoryId = categoryId;
  m_categoryName = categoryName;
  m_dueDate = dueDate.trimmed();

  if (date.isValid()) {
    m_date = date;
  }
  m_startHour = clampHour(startHour);
  m_endHour = clampHour(endHour);
  if (m_endHour < m_startHour) {
    m_endHour = m_startHour;
  }

  qDebug() << "Event constructor: Adding" << timestamps.size() << "timestamps";
  for (const Timestamp &timestamp : timestamps) {
    qDebug() << "  Adding timestamp:" << timestamp.startDate() << "to"
             << timestamp.endDate();
    addTimestamp(timestamp);
    qDebug() << "  Timestamps count after add:" << m_timestamps.size();
  }
  qDebug() << "Event constructor: Final timestamps count:"
           << m_timestamps.size();

  if (m_timestamps.isEmpty() && m_date.isValid()) {
    const QDateTime start(m_date, timeFromHour(m_startHour));
    const QDateTime end(m_date, timeFromHour(m_endHour));
    const Timestamp ts(start, end);
    if (isTimestampValid(ts)) {
      m_timestamps.append(ts);
      emit timestampsChanged(m_timestamps);
    }
  } else {
    syncFromFirstTimestamp();
  }
}

QString Event::title() const { return m_title; }

QString Event::description() const { return m_description; }

QString Event::location() const { return m_location; }

QList<Timestamp> Event::timestamps() const { return m_timestamps; }

QDate Event::date() const { return m_date; }

double Event::startHour() const { return m_startHour; }

double Event::endHour() const { return m_endHour; }

QString Event::categoryId() const { return m_categoryId; }

QString Event::categoryName() const { return m_categoryName; }

QString Event::dueDate() const { return m_dueDate; }

void Event::addTimestamp(const Timestamp &timestamp) {
  if (!isTimestampValid(timestamp)) {
    qWarning() << "Attempted to add invalid timestamp:" << timestamp.startDate()
               << "to" << timestamp.endDate();
    return;
  }

  m_timestamps.append(timestamp);
  qDebug() << "addTimestamp: Added timestamp, total count:"
           << m_timestamps.size();
  if (m_timestamps.size() == 1) {
    syncFromFirstTimestamp();
  }
  emit timestampsChanged(m_timestamps);
}

bool Event::removeTimestamp(const Timestamp &timestamp) {
  const int index = indexOfTimestamp(timestamp);
  if (index < 0) {
    return false;
  }

  m_timestamps.removeAt(index);
  emit timestampsChanged(m_timestamps);

  if (index == 0) {
    if (!m_timestamps.isEmpty()) {
      syncFromFirstTimestamp();
    } else {
      if (!m_date.isNull()) {
        m_date = QDate();
        emit dateChanged(m_date);
      }
      if (!qFuzzyIsNull(m_startHour)) {
        m_startHour = 0.0;
        emit startHourChanged(m_startHour);
      }
      if (!qFuzzyIsNull(m_endHour)) {
        m_endHour = 0.0;
        emit endHourChanged(m_endHour);
      }
    }
  }

  return true;
}

bool Event::updateTimestamp(const Timestamp &timestamp) {
  if (!isTimestampValid(timestamp)) {
    qWarning() << "Attempted to update with invalid timestamp";
    return false;
  }

  const int index = indexOfTimestamp(timestamp);
  if (index < 0) {
    return false;
  }

  m_timestamps[index] = timestamp;
  emit timestampsChanged(m_timestamps);

  if (index == 0) {
    syncFromFirstTimestamp();
  }

  return true;
}

void Event::clearTimestamps() {
  if (m_timestamps.isEmpty()) {
    return;
  }

  m_timestamps.clear();
  emit timestampsChanged(m_timestamps);

  if (!m_date.isNull()) {
    m_date = QDate();
    emit dateChanged(m_date);
  }
  if (!qFuzzyIsNull(m_startHour)) {
    m_startHour = 0.0;
    emit startHourChanged(m_startHour);
  }
  if (!qFuzzyIsNull(m_endHour)) {
    m_endHour = 0.0;
    emit endHourChanged(m_endHour);
  }
}

QVariantList Event::timestampsAsVariantList() const {
  QVariantList list;
  list.reserve(m_timestamps.size());
  for (const Timestamp &ts : m_timestamps) {
    // Convert Timestamp to QVariantMap so QML can access the properties
    // Store QDateTime objects directly - QML should be able to use them
    QVariantMap map;
    QDateTime startDt = ts.startDate();
    QDateTime endDt = ts.endDate();

    // Store both as QDateTime (for direct use) and as milliseconds (for
    // JavaScript Date conversion)
    map.insert("startDate", startDt);
    map.insert("endDate", endDt);
    map.insert("startDateMs",
               startDt.isValid() ? startDt.toMSecsSinceEpoch() : QVariant());
    map.insert("endDateMs",
               endDt.isValid() ? endDt.toMSecsSinceEpoch() : QVariant());
    map.insert("startDateStr",
               startDt.isValid() ? startDt.toString(Qt::ISODate) : QString());
    map.insert("endDateStr",
               endDt.isValid() ? endDt.toString(Qt::ISODate) : QString());

    list.append(map);
  }
  return list;
}

void Event::setTitle(const QString &title) {
  const QString trimmed = title.trimmed();
  if (!isTitleValid(trimmed)) {
    qWarning() << "Attempted to set invalid title";
    return;
  }

  if (m_title == trimmed) {
    return;
  }

  m_title = trimmed;
  emit titleChanged(m_title);
}

void Event::setDescription(const QString &description) {
  const QString trimmed = description.trimmed();
  if (m_description == trimmed) {
    return;
  }

  m_description = trimmed;
  emit descriptionChanged(m_description);
}

void Event::setLocation(const QString &location) {
  const QString trimmed = location.trimmed();
  if (m_location == trimmed) {
    return;
  }

  m_location = trimmed;
  emit locationChanged(m_location);
}

void Event::setDate(const QDate &date) {
  if (m_date == date) {
    return;
  }

  m_date = date;
  emit dateChanged(m_date);
  updateTimestampRange();
}

void Event::setStartHour(double hour) {
  const double clamped = clampHour(hour);
  if (qFuzzyCompare(1.0 + m_startHour, 1.0 + clamped)) {
    return;
  }

  m_startHour = clamped;
  if (m_endHour < m_startHour) {
    m_endHour = m_startHour;
    emit endHourChanged(m_endHour);
  }

  emit startHourChanged(m_startHour);
  updateTimestampRange();
}

void Event::setEndHour(double hour) {
  const double clamped = clampHour(hour);
  if (qFuzzyCompare(1.0 + m_endHour, 1.0 + clamped)) {
    return;
  }

  m_endHour = clamped;
  if (m_endHour < m_startHour) {
    m_startHour = m_endHour;
    emit startHourChanged(m_startHour);
  }

  emit endHourChanged(m_endHour);
  updateTimestampRange();
}

void Event::setCategoryId(const QString &categoryId) {
  if (m_categoryId == categoryId) {
    return;
  }

  m_categoryId = categoryId;
  emit categoryIdChanged(m_categoryId);
}

void Event::setCategoryName(const QString &categoryName) {
  if (m_categoryName == categoryName) {
    return;
  }

  m_categoryName = categoryName;
  emit categoryNameChanged(m_categoryName);
}

void Event::setDueDate(const QString &dueDate) {
  const QString trimmed = dueDate.trimmed();
  if (m_dueDate == trimmed) {
    return;
  }

  m_dueDate = trimmed;
  emit dueDateChanged(m_dueDate);
}

int Event::indexOfTimestamp(const Timestamp &timestamp) const {
  for (int i = 0; i < m_timestamps.size(); ++i) {
    if (m_timestamps.at(i) == timestamp) {
      return i;
    }
  }
  return -1;
}

bool Event::isTitleValid(const QString &title) const {
  return !title.trimmed().isEmpty();
}

bool Event::isTimestampValid(const Timestamp &timestamp) const {
  const QDateTime start = timestamp.startDate();
  const QDateTime end = timestamp.endDate();
  if (!start.isValid() || !end.isValid()) {
    return false;
  }
  return start <= end;
}

void Event::updateTimestampRange() {
  if (!m_date.isValid()) {
    return;
  }

  const QDateTime start(m_date, timeFromHour(m_startHour));
  const QDateTime end(m_date, timeFromHour(m_endHour));
  const Timestamp ts(start, end);
  if (!isTimestampValid(ts)) {
    return;
  }

  bool changed = false;
  if (m_timestamps.isEmpty()) {
    m_timestamps.append(ts);
    changed = true;
  } else if (!(m_timestamps.front() == ts)) {
    m_timestamps.front() = ts;
    changed = true;
  }

  if (changed) {
    emit timestampsChanged(m_timestamps);
  }
}

void Event::syncFromFirstTimestamp() {
  if (m_timestamps.isEmpty()) {
    return;
  }

  const Timestamp &ts = m_timestamps.first();
  const QDateTime start = ts.startDate();
  const QDateTime end = ts.endDate();

  if (start.isValid()) {
    if (m_date != start.date()) {
      m_date = start.date();
      emit dateChanged(m_date);
    }
    const double startFrac = hourFraction(start);
    if (!qFuzzyCompare(1.0 + m_startHour, 1.0 + startFrac)) {
      m_startHour = startFrac;
      emit startHourChanged(m_startHour);
    }
  }

  if (end.isValid()) {
    const double endFrac = hourFraction(end);
    if (!qFuzzyCompare(1.0 + m_endHour, 1.0 + endFrac)) {
      m_endHour = endFrac;
      emit endHourChanged(m_endHour);
    }
  }
}

double Event::hourFraction(const QDateTime &dateTime) {
  const QTime time = dateTime.time();
  return static_cast<double>(time.hour()) +
         static_cast<double>(time.minute()) / 60.0 +
         static_cast<double>(time.second()) / 3600.0;
}
