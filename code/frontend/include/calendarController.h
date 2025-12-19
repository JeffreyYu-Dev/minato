#ifndef calendarController_H
#define calendarController_H

#include <QDateTime>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QList>
#include <QMetaType>
#include <QObject>
#include <QPair>
#include <QString>
#include <QTime>
#include <QUrl>
#include <QUrlQuery>
#include <QUuid>
#include <QVariantList>
#include <QVariantMap>
#include <QtQml>

#include <utility>

#include <auth.h>

#include "conflictDetector.h"
#include "event.h"
#include "timestamp.h"
#include <event.h>
#include <http.h>
#include <task.h>
#include <timestamp.h>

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

  // void getCalendar(QString calendarId);

  Q_INVOKABLE void createCalendar(QString name, QString colour);
  Q_INVOKABLE void joinGroup(QString groupCode);
  Q_INVOKABLE void leaveGroup(QString calendarId);
  Q_INVOKABLE void refreshCalendars();
  Q_INVOKABLE void updateGroupMemberPermission(QString calendarId,
                                               QString memberId,
                                               QString permission);
  Q_INVOKABLE void createCategory(QString calendarId, QString name,
                                  QString colour);
  Q_INVOKABLE void renameCategory(QString calendarId, QString categoryId,
                                  QString newName);
  Q_INVOKABLE void updateCategoryColour(QString calendarId, QString categoryId,
                                        QString newColour);
  Q_INVOKABLE void updateCalendarColour(QString calendarId, QString newColour);
  Q_INVOKABLE void deleteCategory(QString calendarId, QString categoryId);

  Q_INVOKABLE Task *addTask(const QString &title, const QString &description,
                            const QString &location, const QDateTime &dueDate,
                            const Timestamp &timestamp = Timestamp());
  Q_INVOKABLE bool removeTask(Task *task);
  Q_INVOKABLE bool removeTaskAt(int index);
  Q_INVOKABLE void clearTasks();
  Q_INVOKABLE int taskCount() const;
  Q_INVOKABLE Task *taskAt(int index) const;

  Q_INVOKABLE Event *addEvent(const QString &title, const QString &description,
                              const QString &location,
                              const QDateTime &startDateTime,
                              const QDateTime &endDateTime,
                              const QString &categoryId = QString(),
                              const QString &categoryName = QString(),
                              const QString &dueDate = QString());
  Q_INVOKABLE Event *addEventWithTimestamps(
      const QString &title, const QString &description, const QString &location,
      const QVariantList &timestampPairs, const QString &categoryId = QString(),
      const QString &categoryName = QString(),
      const QString &dueDate = QString());
  Q_INVOKABLE bool removeEvent(Event *event);
  Q_INVOKABLE bool removeEventAt(int index);
  Q_INVOKABLE void clearEvents();
  Q_INVOKABLE int eventCount() const;
  Q_INVOKABLE Event *eventAt(int index) const;
  Q_INVOKABLE int indexOfEvent(Event *event) const;
  Q_INVOKABLE void setActiveCalendarId(const QString &calendarId);
  Q_INVOKABLE void
  loadTasksAndEventsFromCalendars(const QVariantList &calendars);
  Q_INVOKABLE QVariantList getConflicts() const;
  void loadSelectedCalendarData();

  QVariantList tasks() const;
  QVariantList events() const;

signals:
  void createCalendarSuccess(bool success);
  void joinGroupSuccess(bool success);
  void leaveGroupSuccess(bool success);
  void calendarsRefreshed();
  void updateMemberPermissionSuccess(bool success);
  void createCategorySuccess(bool success);
  void renameCategorySuccess(bool success);
  void updateCategoryColourSuccess(bool success);
  void updateCalendarColourSuccess(bool success);
  void deleteCategorySuccess(bool success);
  void tasksChanged();
  void eventsChanged();

private:
  QList<Task *> m_tasks;
  QList<Event *> m_events;
  QString m_activeCalendarId;

  QString getEffectiveCalendarId() const;
  QString
  buildUrl(const QString &endpoint,
           const QList<QPair<QString, QString>> &queryParams = {}) const;
  void sendTaskCreated(Task *task) const;
  void sendTaskUpdated(Task *task) const;
  void sendTaskDeleted(const QString &taskId) const;
  void sendTasksCleared() const;
  void sendEventCreated(Event *event) const;
  void sendEventUpdated(Event *event) const;
  void sendEventDeleted(const QString &eventId) const;
  void sendEventsCleared() const;
  void observeTask(Task *task);
  void observeEvent(Event *event);
  Task *addTaskFromData(const QVariantMap &taskData, bool skipSave = true);
  Event *addEventFromData(const QVariantMap &eventData, bool skipSave = true);
  Event *createEventFromData(const QVariantMap &eventData) const;
};

#endif