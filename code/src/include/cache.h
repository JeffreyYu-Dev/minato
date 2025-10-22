#ifndef Cache_H
#define Cache_H

#include <QSettings>
#include <QString>
#include <QVariant>

class Cache {
private:
  QSettings settings;

public:
  Cache() : settings("cs3307", "Minato") {};
  void setItem(const QString &key, const QVariant &value);
  QVariant getItem(const QString &key);
  void removeItem(const QString &key);
};

#endif
