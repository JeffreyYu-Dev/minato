#include "./core/headers/http.h"
#include "QNetworkAccessManager"
#include "QNetworkReply"
#include "QNetworkRequest"
#include "QString"
#include "QUrl"

HTTP::HTTP() { networkManager = new QNetworkAccessManager(this); }

void HTTP::GET(const QString url) {
  QNetworkRequest request(url);
  QNetworkReply *res = networkManager->get(request);

  connect(res, &QNetworkReply::finished, this, [this, res]() {
    if (res->error() == QNetworkReply::NoError) {
      qDebug() << "success!";
    } else {
      qDebug() << "failed!";
    }

    res->deleteLater();
  });
}

void POST() {}

void PATCH() {}

void DELETE() {}
