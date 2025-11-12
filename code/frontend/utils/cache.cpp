#include <QSettings>
#include <QString>
#include <QVariant>
#include <cache.h>

void Cache::setItem(const QString &key, const QVariant &value) {
  settings.setValue(key, value);
}

QVariant Cache::getItem(const QString &key) { return settings.value(key); }

void Cache::removeItem(const QString &key) { settings.remove(key); }
