#include "task.h"

#include <QDebug>

Task::Task(QObject *parent) : QObject(parent) {}

Task::Task(const QString &title, const QString &description,
           const QString &location, const QDateTime &dueDate,
           const Timestamp &timestamp, QObject *parent)
    : QObject(parent) {
  if (isTitleValid(title)) {
    m_title = title.trimmed();
  } else {
    qWarning() << "Task constructed with invalid title";
  }

  m_description = description.trimmed();
  m_location = location.trimmed();

  if (isDueDateValid(dueDate)) {
    m_dueDate = dueDate;
  } else if (dueDate.isValid()) {
    qWarning() << "Task constructed with invalid due date";
  }

  if (timestamp.startDate().isValid() && timestamp.endDate().isValid() &&
      timestamp.startDate() <= timestamp.endDate()) {
    m_timestamp = timestamp;
  } else if (timestamp.startDate().isValid() ||
             timestamp.endDate().isValid()) {
    qWarning() << "Task constructed with invalid timestamp";
  }
}

QString Task::title() const { return m_title; }

QString Task::description() const { return m_description; }

QDateTime Task::dueDate() const { return m_dueDate; }

Timestamp Task::timestamp() const { return m_timestamp; }

QString Task::location() const { return m_location; }

void Task::setTitle(const QString &title) {
  const QString trimmed = title.trimmed();
  if (!isTitleValid(trimmed)) {
    qWarning() << "Attempted to set invalid task title";
    return;
  }

  if (m_title == trimmed) {
    return;
  }

  m_title = trimmed;
  emit titleChanged(m_title);
}

void Task::setDescription(const QString &description) {
  const QString trimmed = description.trimmed();
  if (m_description == trimmed) {
    return;
  }

  m_description = trimmed;
  emit descriptionChanged(m_description);
}

void Task::setLocation(const QString &location) {
  const QString trimmed = location.trimmed();
  if (m_location == trimmed) {
    return;
  }

  m_location = trimmed;
  emit locationChanged(m_location);
}

void Task::setDueDate(const QDateTime &dueDate) {
  if (!isDueDateValid(dueDate)) {
    qWarning() << "Attempted to set invalid task due date";
    return;
  }

  if (m_dueDate == dueDate) {
    return;
  }

  m_dueDate = dueDate;
  emit dueDateChanged(m_dueDate);
}

void Task::setTimestamp(const Timestamp &timestamp) {
  if (!timestamp.startDate().isValid() || !timestamp.endDate().isValid() ||
      timestamp.startDate() > timestamp.endDate()) {
    qWarning() << "Attempted to set invalid task timestamp";
    return;
  }

  if (m_timestamp == timestamp) {
    return;
  }

  m_timestamp = timestamp;
  emit timestampChanged(m_timestamp);
}

bool Task::isTitleValid(const QString &title) const {
  return !title.trimmed().isEmpty();
}

bool Task::isDueDateValid(const QDateTime &dueDate) const {
  return !dueDate.isValid() || dueDate >= QDateTime::currentDateTimeUtc();
}