#include <QJsonDocument>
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

void AppState::setSelectedCalendar(QString data) {
  if (selectedCalendar == data) {
    return;
  }
  selectedCalendar = data;
  emit selectedCalendarChanged();
}

void AppState::setSidebarCalendars(QVariantList data) {
  qDebug() << "setSidebarCalendars called with" << data.size() << "calendars";

  // Use JSON serialization for reliable comparison of nested structures
  QJsonDocument oldDoc = QJsonDocument::fromVariant(sidebarCalendars);
  QJsonDocument newDoc = QJsonDocument::fromVariant(data);

  QByteArray oldJson = oldDoc.toJson(QJsonDocument::Compact);
  QByteArray newJson = newDoc.toJson(QJsonDocument::Compact);

  if (oldJson == newJson) {
    qDebug() << "Calendars data unchanged, skipping signal emission";
    return;
  }

  qDebug() << "Calendars data changed, updating and emitting signal";
  sidebarCalendars = data;
  emit sidebarCalendarsChanged();
}

QVariantList AppState::getSidebarCalendars() {
  //   qDebug() << sidebarCalendars;
  return sidebarCalendars;
}
