// auth.h
#ifndef AUTH_H
#define AUTH_H

#include <QObject>
#include <QtQml>

class Auth : public QObject {
  Q_OBJECT
  QML_ELEMENT

public:
  explicit Auth(QObject *parent = nullptr);
  Q_INVOKABLE void signUp(QString username, QString password, QString firstname,
                          QString lastname);
  Q_INVOKABLE void signIn(QString username, QString password);

  Q_INVOKABLE void logout();

signals:
  void loginSuccess(bool success);
  void signUpSuccess(bool success);
  void logoutSuccess(bool success);
};

#endif
