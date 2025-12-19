
#include <auth.h>
#include <config.h>

Auth::Auth(QObject *parent) : QObject(parent) {}

void Auth::signIn(QString username, QString password) {
  QJsonObject json;
  json["username"] = username;
  json["password"] = password;

  QJsonDocument doc(json);
  QByteArray data = doc.toJson();

  HTTP::getInstance().POST(Config::getApiUrl() + "/auth/login", data);

  connect(&HTTP::getInstance(), &HTTP::postRequestFinished, this,
          [this](const QVariantMap &response, int statusCode) {
            if (statusCode != 200 || response.value("success").toBool() == false) {
              emit signUpSuccess(false);
              return;
            }
            QVariantMap jwt = response.value("jwt").toMap();
            QString token = jwt.value("token").toString();
            QString refreshToken = jwt.value("refreshToken").toString();

            if (token.isEmpty() || refreshToken.isEmpty()) {
              qDebug() << "ERROR: Received empty tokens from login! Token empty:" << token.isEmpty() << "RefreshToken empty:" << refreshToken.isEmpty();
              emit signUpSuccess(false);
              return;
            }

            qDebug() << "Storing tokens from login - token length:" << token.length() << "refreshToken length:" << refreshToken.length();
            Config::storeTokens(token, refreshToken);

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

  HTTP::getInstance().POST(Config::getApiUrl() + "/auth/register", data);

  connect(&HTTP::getInstance(), &HTTP::postRequestFinished, this,
          [this](const QVariantMap &response, int statusCode) {
            if (statusCode != 200 || response.value("success").toBool() == false) {
              emit signUpSuccess(false);
              return;
            }

            QVariantMap jwt = response.value("jwt").toMap();
            QString token = jwt.value("token").toString();
            QString refreshToken = jwt.value("refreshToken").toString();

            if (token.isEmpty() || refreshToken.isEmpty()) {
              qDebug() << "ERROR: Received empty tokens from signup! Token empty:" << token.isEmpty() << "RefreshToken empty:" << refreshToken.isEmpty();
              emit signUpSuccess(false);
              return;
            }

            qDebug() << "Storing tokens from signup - token length:" << token.length() << "refreshToken length:" << refreshToken.length();
            Config::storeTokens(token, refreshToken);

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

  // TODO: tell the backend

  emit logoutSuccess(true);
}

void Auth::deleteTokensFromCache() {
  Config::removeAccessToken();
  Config::removeRefreshToken();
  qDebug() << "Deleted auth token from cache";
}

void Auth::autoLogin() {
  QString refreshToken = Config::getRefreshToken();

  if (refreshToken.isEmpty()) {
    qDebug() << "No refresh token found in cache. Auto-login failed.";
    return;
  }

  QString url = Config::getApiUrl() + "/auth/token/" + refreshToken + "/valid";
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

// takes in recovery code and change password
void Auth::useRecoveryCode(QString username, QString recoveryCode,
                           QString newPassword) {
  QJsonObject json;
  json["username"] = username;
  json["recoveryCode"] = recoveryCode;
  json["newPassword"] = newPassword;

  QJsonDocument doc(json);
  QByteArray data = doc.toJson();

  QString url = Config::getApiUrl() + "/auth/password-recovery";
  HTTP::getInstance().POST(url, data);

  connect(
      &HTTP::getInstance(), &HTTP::postRequestFinished, this,
      [this](const QVariantMap &response, int statusCode) {
        bool success = response.value("success").toBool() && statusCode == 200;
        emit recoverySuccess(success);
      },
      Qt::SingleShotConnection);
}