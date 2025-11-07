// auth.h
#ifndef AUTH_H
#define AUTH_H

#include <QObject>
#include <QString>
#include <QtQml>
#include <cache.h>

class Auth : public QObject {
  Q_OBJECT
  QML_ELEMENT
  Cache cache;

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

  void token();
  QString getTokenFromCache();
  QString getRefreshTokenFromCache();

signals:
  void loginSuccess(bool success);
  void signUpSuccess(bool success);
  void logoutSuccess(bool success);
};

#endif
