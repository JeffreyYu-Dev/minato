#include <QJsonDocument>
#include <QJsonObject>
#include <auth.h>
#include <http.h>
#include <qdebug.h>

Auth::Auth(QObject *parent) : QObject(parent) {}

void Auth::signIn(QString username, QString password) {
  QJsonObject json;
  json["username"] = username;
  json["password"] = password;

  QJsonDocument doc(json);
  QByteArray data = doc.toJson();

  HTTP::getInstance().POST("http://localhost:3000/auth/login", data);

  connect(&HTTP::getInstance(), &HTTP::postRequestFinished, this,
          [this](const QVariantMap &response) {
            emit loginSuccess(response["success"].toBool());
          });

  //   TODO: cache token
}

void Auth::signUp(QString username, QString password, QString firstname,
                  QString lastname) {
  QJsonObject json;
  json["username"] = username;
  json["password"] = password;
  json["firstName"] = firstname;
  json["lastName"] = lastname;

  QJsonDocument doc(json);
  QByteArray data = doc.toJson();

  HTTP::getInstance().POST("http://localhost:3000/auth/register", data);

  connect(&HTTP::getInstance(), &HTTP::postRequestFinished, this,
          [this](const QVariantMap &response) {
            emit signUpSuccess(response["success"].toBool());
          });

  //   TODO: cache token
}

void Auth::logout() {}
