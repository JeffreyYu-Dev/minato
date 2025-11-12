#ifndef calendarController_H
#define calendarController_H

#include <QObject>
#include <QDateTime>
#include <QList>
#include <QPair>
#include <QString>
#include <QVariantList>
#include <QVariantMap>
#include <QtQml>

#include <auth.h>

#include "event.h"
#include "task.h"
#include "timestamp.h"
// create calendar
// create category under calendar
// delete calendar
// change member permission

class CalendarController : public QObject {
  Q_OBJECT
  QML_ELEMENT
  mutable Auth auth;

  Q_PROPERTY(QVariantList tasks READ tasks NOTIFY tasksChanged)
  Q_PROPERTY(QVariantList events READ events NOTIFY eventsChanged)

public:
  CalendarController();
  ~CalendarController() override;

  void getCalendar(QString calendarId);

  Q_INVOKABLE void createCategory(QString calendarId, QString name,
                                  QString colour);

  Q_INVOKABLE Task *addTask(const QString &title, const QString &description,
                            const QString &location,
                            const QDateTime &dueDate,
                            const Timestamp &timestamp = Timestamp());
  Q_INVOKABLE bool removeTask(Task *task);
  Q_INVOKABLE bool removeTaskAt(int index);
  Q_INVOKABLE void clearTasks();
  Q_INVOKABLE int taskCount() const;
  Q_INVOKABLE Task *taskAt(int index) const;

  Q_INVOKABLE Event *addEvent(const QString &title,
                              const QString &description,
                              const QString &location,
                              const QDateTime &startDateTime,
                              const QDateTime &endDateTime,
                              const QString &categoryId = QString(),
                              const QString &categoryName = QString(),
                              const QString &dueDate = QString());
  Q_INVOKABLE bool removeEvent(Event *event);
  Q_INVOKABLE bool removeEventAt(int index);
  Q_INVOKABLE void clearEvents();
  Q_INVOKABLE int eventCount() const;
  Q_INVOKABLE Event *eventAt(int index) const;
  Q_INVOKABLE int indexOfEvent(Event *event) const;

  QVariantList tasks() const;
  QVariantList events() const;

signals:
  void createCategorySuccess(bool success);
  void tasksChanged();
  void eventsChanged();

private:
  QList<Task *> m_tasks;
  QList<Event *> m_events;
  QString m_activeCalendarId;

  QVariantMap authHeaders() const;
  QString buildUrl(const QString &endpoint,
                   const QList<QPair<QString, QString>> &queryParams = {}) const;
  void sendTaskCreated(Task *task) const;
  void sendTaskUpdated(Task *task) const;
  void sendTaskDeleted(const QString &taskId) const;
  void sendTasksCleared() const;
  void sendEventCreated(Event *event) const;
  void sendEventDeleted(const QString &eventId) const;
  void sendEventsCleared() const;
  void observeTask(Task *task);
};

#endif