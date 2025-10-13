#ifndef HTTP_H
#define HTTP_H
#include "QObject"
#include <QNetworkAccessManager>
#include <QString>

class HTTP : public QObject {
public:
  explicit HTTP();

  void GET(const QString url);

  void POST();

  void PATCH();

  void DELETE();

private:
  QNetworkAccessManager *networkManager;
};

#endif
