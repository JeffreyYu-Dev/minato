// auth.h
#ifndef AUTH_H
#define AUTH_H

#include <QJsonDocument>
#include <QJsonObject>
#include <QObject>

#include <QString>
#include <QtQml>
#include <appState.h>
#include <config.h>
#include <http.h>
#include <qdebug.h>

class Auth : public QObject {
  Q_OBJECT
  QML_ELEMENT

private:
  void storeTokens(const QString &authToken, const QString &refreshToken);
  void deleteTokensFromCache();

public:
  explicit Auth(QObject *parent = nullptr);
  Q_INVOKABLE void signUp(QString username, QString password, QString firstname,
                          QString lastname);
  Q_INVOKABLE void signIn(QString username, QString password);
  Q_INVOKABLE void logout();
  Q_INVOKABLE void autoLogin();
  Q_INVOKABLE void useRecoveryCode(QString username, QString recoveryCode,
                                   QString newPassword);

  void token();

signals:
  void loginSuccess(bool success);
  void signUpSuccess(bool success);
  void logoutSuccess(bool success);
  void recoverySuccess(bool success);
};

#endif
