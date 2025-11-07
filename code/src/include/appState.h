#ifndef AppState_H
#define AppState_H

#include <QJsonObject>
#include <QObject>
#include <QVariantList>
#include <QVariantMap>
#include <QtQml>

class AppState : public QObject {
  Q_OBJECT
  QML_ELEMENT
  QML_SINGLETON
  Q_PROPERTY(QVariantMap user READ getUser WRITE setUser NOTIFY userChanged)
  Q_PROPERTY(QVariantList sidebarCalendars READ getSidebarCalendars WRITE
                 setSidebarCalendars NOTIFY sidebarCalendarsChanged)
  Q_PROPERTY(QString selectedCalendar READ getSelectedCalendar WRITE
                 setSelectedCalendar NOTIFY selectedCalendarChanged)

public:
  static AppState *create(QQmlEngine *, QJSEngine *) { return instance(); }

  static AppState *instance();
  // store user details
  void setUser(QVariantMap userDetails);
  Q_INVOKABLE QVariantMap getUser();

  void setSidebarCalendars(QVariantList data);
  Q_INVOKABLE QVariantList getSidebarCalendars();

  Q_INVOKABLE void storeCalendar(const QVariantMap data);

  //   Q_INVOKABLE QVariantMap getCalendar(const QString &id);

  Q_INVOKABLE QString getSelectedCalendar();
  Q_INVOKABLE void setSelectedCalendar(QString data);

signals:
  void userChanged();
  void sidebarCalendarsChanged();
  void selectedCalendarChanged();

private:
  QVariantMap user;
  QVariantList sidebarCalendars;
  AppState(QObject *parent = nullptr) : QObject(parent) {}
  QHash<QString, QVariantMap> calendars;
  QString selectedCalendar = "My Calendar";
};

#endif
