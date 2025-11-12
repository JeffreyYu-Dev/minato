#include <QJsonDocument>
#include <QJsonObject>
#include <appState.h>
#include <auth.h>
#include <cache.h>
#include <http.h>
#include <qdebug.h>

void Auth::storeTokens(const QString &authToken, const QString &refreshToken) {
  cache.setItem("token", authToken);
  cache.setItem("refreshToken", refreshToken);
}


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
            if (response.value("success").toBool() == false) {
              emit signUpSuccess(false);
              return;
            }
            QVariantMap jwt = response.value("jwt").toMap();
            QString token = jwt.value("token").toString();
            QString refreshToken = jwt.value("refreshToken").toString();

            qDebug() << "Storing tokens from login";
            Auth::storeTokens(token, refreshToken);

            //   store user in app state
            AppState::instance()->setUser(response["session"].toMap());
            AppState::instance()->setSidebarCalendars(
                response["calendars"].toList());

            emit loginSuccess(response.value("success").toBool());
          });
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
            if (response.value("success").toBool() == false) {
              emit signUpSuccess(false);
              return;
            }

            QVariantMap jwt = response.value("jwt").toMap();
            QString token = jwt.value("token").toString();
            QString refreshToken = jwt.value("refreshToken").toString();

            qDebug() << "Storing tokens from signup";
            Auth::storeTokens(token, refreshToken);

            //   store user in app state

            AppState::instance()->setUser(response["session"].toMap());
            AppState::instance()->setSidebarCalendars(
                response["calendars"].toList());
            emit signUpSuccess(response.value("success").toBool());
          });
}

// logout and call deleteTokensFromCache
void Auth::logout() {
  // how to log out
  // delete cached tokens
  // move back to login screen
  // delete from database session?
  Auth::deleteTokensFromCache();

  emit logoutSuccess(true);
}

QString Auth::getTokenFromCache() {
  QString token = cache.getItem("token").toString();
  qDebug() << "Retrieved auth token from cache:" << token;
  return token;
}

QString Auth::getRefreshTokenFromCache() {
  QString refreshToken = cache.getItem("refreshToken").toString();
  qDebug() << "Retrieved refresh token from cache:" << refreshToken;
  return refreshToken;
}

void Auth::deleteTokensFromCache() {
  cache.removeItem("token");
  cache.removeItem("refreshToken");
  qDebug() << "Deleted auth token from cache";
}

void Auth::autoLogin() {
  QString refreshToken = Auth::getRefreshTokenFromCache();

  if (refreshToken.isEmpty()) {
    qDebug() << "No refresh token found in cache. Auto-login failed.";
    return;
  }

  QString url = "http://localhost:3000/auth/token/" + refreshToken + "/valid";
  qDebug() << url;
  //   check if the refresh token is valid by making a request to
  //   the backend
  HTTP::getInstance().GET(url);

  connect(&HTTP::getInstance(), &HTTP::getRequestFinished, this,
          [this](const QVariantMap &response) {
            bool isValid = response["valid"].toBool();
            if (isValid) {
              qDebug() << "Refresh token is valid. Auto-login successful.";

              AppState::instance()->setUser(response["session"].toMap());
              AppState::instance()->setSidebarCalendars(
                  response["calendars"].toList());

              emit loginSuccess(true);
            } else {
              qDebug() << "Refresh token is invalid. Auto-login failed.";
              return;
            }
          });

  //   need to check if the refresh token is valid after 30 days
}

// to get a new token using refresh token
void Auth::token() {}
