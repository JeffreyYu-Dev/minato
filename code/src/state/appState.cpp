#include <QVariantMap>
#include <appState.h>
#include <qdebug.h>

void AppState::setUser(QVariantMap userDetails) {
  user = userDetails;
  emit userChanged();
}

QVariantMap AppState::getUser() { return user; }

AppState *AppState::instance() {
  static AppState *s_instance = new AppState();
  return s_instance;
}

void AppState::storeCalendar(const QVariantMap data) {}

QString AppState::getSelectedCalendar() { return selectedCalendar; }

void AppState::setSelectedCalendar(QString data) { selectedCalendar = data; }

void AppState::setSidebarCalendars(QVariantList data) {
  sidebarCalendars = data;
}

QVariantList AppState::getSidebarCalendars() {
  //   qDebug() << sidebarCalendars;
  return sidebarCalendars;
}
