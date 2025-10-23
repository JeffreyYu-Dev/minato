#include <QDebug>
#include <QJsonDocument>
#include <QJsonObject>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QString>
#include <QUrl>
#include <http.h>

QVariantMap jsonToMap(const QByteArray &json) {
  QJsonDocument doc = QJsonDocument::fromJson(json);
  QJsonObject obj = doc.object();
  return obj.toVariantMap();
}

HTTP::HTTP() : QObject(nullptr) {
  networkManager = new QNetworkAccessManager(this);
}

void HTTP::GET(const QString &url, const QVariantMap &headers) {
  QNetworkRequest request(url);
  QNetworkReply *res = networkManager->get(request);

  for (auto it = headers.constBegin(); it != headers.constEnd(); ++it) {
    request.setRawHeader(it.key().toUtf8(), it.value().toString().toUtf8());
  }

  connect(res, &QNetworkReply::finished, this, [this, res]() {
    if (res->error() == QNetworkReply::NoError) {
      QVariantMap map = jsonToMap(res->readAll());
      qDebug() << "GET: success!";
      emit getRequestFinished(map);

    } else {
      QVariantMap map = jsonToMap(res->readAll());
      qDebug() << "GET: failed!";
      emit getRequestFinished(map);
    }
    res->deleteLater();
  });
}

void HTTP::POST(const QString &url, const QByteArray &data,
                const QVariantMap &headers) {
  QNetworkRequest request(url);

  // Set default content type
  request.setHeader(QNetworkRequest::ContentTypeHeader,
                    "application/json; charset=utf-8");

  // Add custom headers
  for (auto it = headers.constBegin(); it != headers.constEnd(); ++it) {
    request.setRawHeader(it.key().toUtf8(), it.value().toString().toUtf8());
  }

  QNetworkReply *res = networkManager->post(request, data);
  connect(res, &QNetworkReply::finished, this, [this, res]() {
    if (res->error() == QNetworkReply::NoError) {
      QVariantMap map = jsonToMap(res->readAll());
      qDebug() << "POST: success!";
      emit postRequestFinished(map);
    } else {
      QVariantMap map = jsonToMap(res->readAll());
      qDebug() << "POST: failed!";
      emit postRequestFinished(map);
    }
    res->deleteLater();
  });
}

void HTTP::PATCH() {}

void HTTP::DELETE(const QString &url, const QByteArray &data) {
  QNetworkRequest request(url);
  QNetworkReply *res = networkManager->deleteResource(request);

  connect(res, &QNetworkReply::finished, this, [this, res]() {
    if (res->error() == QNetworkReply::NoError) {
      QVariantMap map = jsonToMap(res->readAll());
      qDebug() << "DELETE: success!";
      emit postRequestFinished(map);
    } else {
      QVariantMap map = jsonToMap(res->readAll());
      qDebug() << "DELETE: failed!";
      emit postRequestFinished(map);
    }
    res->deleteLater();
  });
}
