
// profile.h
#ifndef PROFILE_H
#define PROFILE_H

#include <QObject>
#include <QString>
#include <QVariantList>
#include <QtQml>
#include <cache.h>

class Profile : public QObject {
  Q_OBJECT
  QML_ELEMENT
  Cache cache;

public:
  explicit Profile(QObject *parent = nullptr);
  Q_INVOKABLE void fetchRecoveryCodes();
  Q_INVOKABLE void changeUsername(QString newUsername);
  Q_INVOKABLE void changePassword(QString currentPassword, QString newPassword);
  Q_INVOKABLE void changeName(QString firstName, QString lastName);

signals:
  void recoveryCodesFetched(QVariantList codes);
  void recoveryCodesError(QString error);
  void usernameChangeSuccess(bool success, QString message);
  void passwordChangeSuccess(bool success, QString message);
  void nameChangeSuccess(bool success, QString message);
  void usernameChangeError(QString error);
  void passwordChangeError(QString error);
  void nameChangeError(QString error);

private:
  QString getTokenFromCache();
};

#endif
