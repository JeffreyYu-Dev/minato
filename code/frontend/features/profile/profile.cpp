
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <cache.h>
#include <http.h>
#include <profile.h>
#include <qdebug.h>
#include <appState.h>

Profile::Profile(QObject *parent) : QObject(parent) {}

QString Profile::getTokenFromCache() {
  QString token = cache.getItem("token").toString();
  qDebug() << "Retrieved auth token from cache for profile operations:"
           << token;
  return token;
}

void Profile::fetchRecoveryCodes() {
  QString token = getTokenFromCache();
  if (token.isEmpty()) {
    emit recoveryCodesError("No authentication token found");
    return;
  }

  QVariantMap headers;
  headers["Authorization"] = "Bearer " + token;

  HTTP::getInstance().GET("http://localhost:3000/api/user/recovery-codes",
                          headers);

  connect(&HTTP::getInstance(), &HTTP::getRequestFinished, this,
          [this](const QVariantMap &response, int statusCode) {
            qDebug() << "Recovery codes response status:" << statusCode;
            qDebug() << "Recovery codes response data:" << response;
            
            if (statusCode == 200) {
              QVariantList codes;
              
              // The API returns { "recoveryCodes": [...] }
              if (response.contains("recoveryCodes")) {
                QVariant recoveryCodesVar = response.value("recoveryCodes");
                qDebug() << "Found recoveryCodes field, type:" << recoveryCodesVar.typeName();
                codes = recoveryCodesVar.toList();
                qDebug() << "Converted to list, size:" << codes.size();
              } else {
                qDebug() << "Response keys:" << response.keys();
                qDebug() << "Warning: 'recoveryCodes' field not found in response";
                emit recoveryCodesError("Invalid response format: recoveryCodes field not found");
                return;
              }
              
              if (codes.isEmpty()) {
                qDebug() << "Warning: recoveryCodes array is empty";
                emit recoveryCodesError("No recovery codes found");
              } else {
                qDebug() << "Recovery codes fetched successfully. Count:" << codes.size();
                qDebug() << "Recovery codes:" << codes;
                emit recoveryCodesFetched(codes);
              }
            } else {
              QString errorMsg = response.value("error").toString();
              if (errorMsg.isEmpty()) {
                errorMsg = response.value("message").toString();
              }
              if (errorMsg.isEmpty()) {
                errorMsg = "Failed to fetch recovery codes";
              }
              qDebug() << "Error fetching recovery codes. Status:" << statusCode << "Error:" << errorMsg;
              emit recoveryCodesError(errorMsg);
            }
          });

  connect(&HTTP::getInstance(), &HTTP::getRequestError, this,
          [this](const QVariantMap &error, int statusCode) {
            QString errorMsg = error.value("error").toString();
            if (errorMsg.isEmpty()) {
              errorMsg = error.value("message").toString();
            }
            if (errorMsg.isEmpty()) {
              errorMsg = "Network error: Failed to fetch recovery codes";
            }
            qDebug() << "Error fetching recovery codes:" << errorMsg;
            emit recoveryCodesError(errorMsg);
          });
}

void Profile::changeUsername(QString newUsername) {
  QString token = getTokenFromCache();
  if (token.isEmpty()) {
    emit usernameChangeError("No authentication token found");
    return;
  }

  if (newUsername.isEmpty()) {
    emit usernameChangeError("Username cannot be empty");
    return;
  }

  QJsonObject json;
  json["username"] = newUsername;

  QJsonDocument doc(json);
  QByteArray data = doc.toJson();

  QVariantMap headers;
  headers["Authorization"] = "Bearer " + token;

  HTTP::getInstance().PATCH("http://localhost:3000/api/user/profile/username", data,
                            headers);

  connect(&HTTP::getInstance(), &HTTP::patchRequestFinished, this,
          [this, newUsername](const QVariantMap &response, int statusCode) {
            if (statusCode == 200 || statusCode == 204) {
              QString message = response.value("message").toString();
              if (message.isEmpty()) {
                message = "Username changed successfully";
              }
              qDebug() << "Username changed successfully";
              QVariantMap user = AppState::instance()->getUser();
              user["username"] = newUsername;
              AppState::instance()->setUser(user);
              emit usernameChangeSuccess(true, message);
            } else {
              QString errorMsg = response.value("error").toString();
              if (errorMsg.isEmpty()) {
                errorMsg = response.value("message").toString();
              }
              if (errorMsg.isEmpty()) {
                errorMsg = "Failed to change username";
              }
              emit usernameChangeError(errorMsg);
            }
          });

  connect(&HTTP::getInstance(), &HTTP::patchRequestError, this,
          [this](const QVariantMap &error, int statusCode) {
            QString errorMsg = error.value("error").toString();
            if (errorMsg.isEmpty()) {
              errorMsg = error.value("message").toString();
            }
            if (errorMsg.isEmpty()) {
              errorMsg = "Network error: Failed to change username";
            }
            qDebug() << "Error changing username:" << errorMsg;
            emit usernameChangeError(errorMsg);
          });
}

void Profile::changePassword(QString currentPassword, QString newPassword) {
  QString token = getTokenFromCache();
  if (token.isEmpty()) {
    emit passwordChangeError("No authentication token found");
    return;
  }

  if (currentPassword.isEmpty() || newPassword.isEmpty()) {
    emit passwordChangeError("Password cannot be empty");
    return;
  }

  if (newPassword.length() < 6) {
    emit passwordChangeError("New password must be at least 6 characters");
    return;
  }

  QJsonObject json;
  json["currentPassword"] = currentPassword;
  json["newPassword"] = newPassword;

  QJsonDocument doc(json);
  QByteArray data = doc.toJson();

  QVariantMap headers;
  headers["Authorization"] = "Bearer " + token;

  HTTP::getInstance().PATCH("http://localhost:3000/api/user/profile/password", data,
                            headers);

  connect(&HTTP::getInstance(), &HTTP::patchRequestFinished, this,
          [this](const QVariantMap &response, int statusCode) {
            if (statusCode == 200 || statusCode == 204) {
              QString message = response.value("message").toString();
              if (message.isEmpty()) {
                message = "Password changed successfully";
              }
              qDebug() << "Password changed successfully";
              emit passwordChangeSuccess(true, message);
            } else {
              QString errorMsg = response.value("error").toString();
              if (errorMsg.isEmpty()) {
                errorMsg = response.value("message").toString();
              }
              if (errorMsg.isEmpty()) {
                errorMsg = "Failed to change password";
              }
              emit passwordChangeError(errorMsg);
            }
          });

  connect(&HTTP::getInstance(), &HTTP::patchRequestError, this,
          [this](const QVariantMap &error, int statusCode) {
            QString errorMsg = error.value("error").toString();
            if (errorMsg.isEmpty()) {
              errorMsg = error.value("message").toString();
            }
            if (errorMsg.isEmpty()) {
              errorMsg = "Network error: Failed to change password";
            }
            qDebug() << "Error changing password:" << errorMsg;
            emit passwordChangeError(errorMsg);
          });
}

void Profile::changeName(QString firstName, QString lastName) {
  QString token = getTokenFromCache();
  if (token.isEmpty()) {
    emit nameChangeError("No authentication token found");
    return;
  }

  if (firstName.isEmpty() || lastName.isEmpty()) {
    emit nameChangeError("First name and last name cannot be empty");
    return;
  }

  QJsonObject json;
  json["firstName"] = firstName;
  json["lastName"] = lastName;

  QJsonDocument doc(json);
  QByteArray data = doc.toJson();

  QVariantMap headers;
  headers["Authorization"] = "Bearer " + token;

  HTTP::getInstance().PATCH("http://localhost:3000/api/user/profile/name", data,
                            headers);

  connect(&HTTP::getInstance(), &HTTP::patchRequestFinished, this,
          [this, firstName, lastName](const QVariantMap &response, int statusCode) {
            if (statusCode == 200 || statusCode == 204) {
              QString message = response.value("message").toString();
              if (message.isEmpty()) {
                message = "Name changed successfully";
              }
              qDebug() << "Name changed successfully";
              QVariantMap user = AppState::instance()->getUser();
              user["firstName"] = firstName;
              user["lastName"] = lastName;
              // Also set firstname/lastname for compatibility
              user["firstname"] = firstName;
              user["lastname"] = lastName;
              AppState::instance()->setUser(user);
              emit nameChangeSuccess(true, message);
            } else {
              QString errorMsg = response.value("error").toString();
              if (errorMsg.isEmpty()) {
                errorMsg = response.value("message").toString();
              }
              if (errorMsg.isEmpty()) {
                errorMsg = "Failed to change name";
              }
              emit nameChangeError(errorMsg);
            }
          });

  connect(&HTTP::getInstance(), &HTTP::patchRequestError, this,
          [this](const QVariantMap &error, int statusCode) {
            QString errorMsg = error.value("error").toString();
            if (errorMsg.isEmpty()) {
              errorMsg = error.value("message").toString();
            }
            if (errorMsg.isEmpty()) {
              errorMsg = "Network error: Failed to change name";
            }
            qDebug() << "Error changing name:" << errorMsg;
            emit nameChangeError(errorMsg);
          });
}


