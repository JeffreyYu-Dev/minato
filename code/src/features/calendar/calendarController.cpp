#include <QString>
#include <QVariantMap>
#include <auth.h>
#include <calendarController.h>
#include <http.h>

CalendarController::CalendarController() {}

void CalendarController::getCalendar(QString calendarId) {

  QVariantMap headers;
  headers["Authorization"] = "Bearer " + auth.getTokenFromCache();

  QString url = "http://localhost:3000/api/calendar?calendarId=" + calendarId;

  HTTP::getInstance().GET(url, headers);

  connect(&HTTP::getInstance(), &HTTP::getRequestFinished, this,
          [this](const QVariantMap &response) { qDebug() << response; });
}

void CalendarController::createCategory(QString calendarId, QString name,
                                        QString colour) {

  QJsonObject json;
  json["title"] = name;
  json["colour"] = colour;

  QJsonDocument doc(json);
  QByteArray data = doc.toJson();

  QVariantMap headers;
  headers["Authorization"] = "Bearer " + auth.getTokenFromCache();

  QString url =
      "http://localhost:3000/api/calendar/category?calendarId=" + calendarId;

  HTTP::getInstance().POST(url, data, headers);

  connect(
      &HTTP::getInstance(), &HTTP::getRequestFinished, this,
      [this](const QVariantMap &response) {
        if (response.value("success").toBool() == false) {
          emit createCategorySuccess(response.value("success").toBool());
        }
      },
      Qt::AutoConnection);
}
