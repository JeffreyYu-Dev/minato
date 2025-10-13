#include <QSettings>
#include <qstring.h>

class Cache {
private:
  QSettings settings; // Created on stack, no pointers!

  Cache() : settings("cs3307", "Minato") {}

  Cache(const Cache &) = delete;
  Cache &operator=(const Cache &) = delete;

public:
  static Cache &instance() {
    static Cache instance;
    return instance;
  }

  void setItem(const QString &key, const QVariant &value) {
    settings.setValue(key, value);
  }

  QVariant getItem(const QString &key) { return settings.value(key); }
};
