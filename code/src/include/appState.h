#ifndef AppState_H
#define AppState_H

#include <QJsonObject>
#include <cache.h>

class AppState {
private:
  static Cache cache;

public:
  static void setUserData(const QJsonObject &json);
  static QJsonObject getUserData();
  static void clearUserData();
};

#endif
