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

  // Set headers BEFORE making the request
  for (auto it = headers.constBegin(); it != headers.constEnd(); ++it) {
    request.setRawHeader(it.key().toUtf8(), it.value().toString().toUtf8());
  }

  QNetworkReply *res = networkManager->get(request);

  connect(res, &QNetworkReply::finished, this, [this, res]() {
    QByteArray responseData = res->readAll();
    QVariantMap map = jsonToMap(responseData);
    int statusCode =
        res->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();

    // Always print the response for debugging
    qDebug() << "GET Response [" << statusCode << "]:" << responseData;

    if (res->error() == QNetworkReply::NoError) {
      qDebug() << "GET: success!";
      emit getRequestFinished(map, statusCode);
    } else {
      qDebug() << "GET: failed with error:" << res->errorString();
      emit getRequestError(map, statusCode);
    }
    res->deleteLater();
  });
}

void HTTP::POST(const QString &url, const QByteArray &data,
                const QVariantMap &headers) {
  QNetworkRequest request(url);
  request.setHeader(QNetworkRequest::ContentTypeHeader,
                    "application/json; charset=utf-8");

  for (auto it = headers.constBegin(); it != headers.constEnd(); ++it) {
    request.setRawHeader(it.key().toUtf8(), it.value().toString().toUtf8());
  }

  QNetworkReply *res = networkManager->post(request, data);

  connect(res, &QNetworkReply::finished, this, [this, res]() {
    QByteArray responseData = res->readAll();
    QVariantMap map = jsonToMap(responseData);
    int statusCode =
        res->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();

    qDebug() << "POST Response [" << statusCode << "]:" << responseData;

    if (res->error() == QNetworkReply::NoError) {
      qDebug() << "POST: success!";
      emit postRequestFinished(map, statusCode);
    } else {
      qDebug() << "POST: failed with error:" << res->errorString();
      emit postRequestError(map, statusCode);
    }
    res->deleteLater();
  });
}

void HTTP::DELETE(const QString &url, const QVariantMap &headers) {
  QNetworkRequest request(url);

  for (auto it = headers.constBegin(); it != headers.constEnd(); ++it) {
    request.setRawHeader(it.key().toUtf8(), it.value().toString().toUtf8());
  }

  QNetworkReply *res = networkManager->deleteResource(request);

  connect(res, &QNetworkReply::finished, this, [this, res]() {
    QByteArray responseData = res->readAll();
    QVariantMap map = jsonToMap(responseData);
    int statusCode =
        res->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();

    qDebug() << "DELETE Response [" << statusCode << "]:" << responseData;

    if (res->error() == QNetworkReply::NoError) {
      qDebug() << "DELETE: success!";
      emit deleteRequestFinished(map, statusCode);
    } else {
      qDebug() << "DELETE: failed with error:" << res->errorString();
      emit deleteRequestError(map, statusCode);
    }
    res->deleteLater();
  });
}

void HTTP::PATCH(const QString &url, const QByteArray &data,
                 const QVariantMap &headers) {
  QNetworkRequest request(url);
  request.setHeader(QNetworkRequest::ContentTypeHeader,
                    "application/json; charset=utf-8");

  for (auto it = headers.constBegin(); it != headers.constEnd(); ++it) {
    request.setRawHeader(it.key().toUtf8(), it.value().toString().toUtf8());
  }

  QNetworkReply *res =
      networkManager->sendCustomRequest(request, "PATCH", data);

  connect(res, &QNetworkReply::finished, this, [this, res]() {
    QByteArray responseData = res->readAll();
    QVariantMap map = jsonToMap(responseData);
    int statusCode =
        res->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();

    qDebug() << "PATCH Response [" << statusCode << "]:" << responseData;

    if (res->error() == QNetworkReply::NoError) {
      qDebug() << "PATCH: success!";
      emit patchRequestFinished(map, statusCode);
    } else {
      qDebug() << "PATCH: failed with error:" << res->errorString();
      emit patchRequestError(map, statusCode);
    }
    res->deleteLater();
  });
}
