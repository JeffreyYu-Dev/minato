#include <QDebug>
#include <QJsonDocument>
#include <QJsonObject>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QObject>
#include <QString>
#include <QUrl>
#include <config.h>
#include <http.h>
#include <jwtDecoder.h>
#include <qdebug.h>
#include <utility>

QVariantMap jsonToMap(const QByteArray &json) {
  QJsonDocument doc = QJsonDocument::fromJson(json);
  QJsonObject obj = doc.object();
  return obj.toVariantMap();
}

void getNewTokens(
    const QString &refreshToken,
    std::function<void(const QString &, const QString &)> callback) {
  // Safety check: don't attempt token refresh with empty refresh token
  if (refreshToken.isEmpty()) {
    qDebug() << "getNewTokens called with empty refresh token - aborting";
    return;
  }

  QString url = Config::getApiUrl() + "/auth/token";

  HTTP &http = HTTP::getInstance();

  QJsonObject json;
  json["refreshToken"] = refreshToken;
  QJsonDocument doc(json);
  QByteArray data = doc.toJson();

  // Connect to POST success signal
  QObject::connect(
      &http, &HTTP::postRequestFinished, &http,
      [callback](const QVariantMap &response, int statusCode) {
        // Only proceed if status code is 200 and we have valid tokens
        if (statusCode == 200) {
          QString accessToken = response["token"].toString();
          QString refreshToken = response["refreshToken"].toString();

          // Only call callback if we have valid tokens
          if (!accessToken.isEmpty() && !refreshToken.isEmpty()) {
            qDebug() << "Token refresh successful";
            callback(accessToken, refreshToken);
          } else {
            qDebug() << "Token refresh failed: empty tokens in response";
            // Don't call callback - this will prevent the original request from
            // being sent
          }
        } else {
          qDebug() << "Token refresh failed with status code:" << statusCode;
          // Don't call callback - this will prevent the original request from
          // being sent
        }
      },
      Qt::SingleShotConnection);

  // Also handle errors
  QObject::connect(
      &http, &HTTP::postRequestError, &http,
      [](const QVariantMap &response, int statusCode) {
        qDebug() << "Token refresh error with status code:" << statusCode;
        // Don't call callback - this will prevent the original request from
        // being sent
      },
      Qt::SingleShotConnection);

  http.POST(url, data);
}
// validate the session
void validateSession(const QString &token, std::function<void()> onReady) {
  qDebug() << "validating!";
  jwtDecoder decoder;

  bool expired = decoder.isTokenExpired(token);

  if (!expired) {
    qDebug() << "token not expired";
    onReady(); // Token is good, proceed immediately
    return;
  }

  qDebug() << "token is expired";

  QString refreshToken = Config::getRefreshToken();

  if (refreshToken.isEmpty()) {
    qDebug() << "No refresh token available";
    // Don't proceed with the request
    return;
  }

  if (decoder.isTokenExpired(refreshToken)) {
    qDebug() << "refresh token is expired";
    // Handle this case - maybe redirect to login?
    // Don't clear tokens here - let the user handle it
    return;
  }

  // Wait for tokens to refresh, THEN call onReady
  getNewTokens(refreshToken, [onReady](const QString &accessToken,
                                       const QString &refreshToken) {
    // Only store tokens if they're valid
    if (!accessToken.isEmpty() && !refreshToken.isEmpty()) {
      Config::storeTokens(accessToken, refreshToken);
      qDebug() << "Tokens refreshed, now ready";
      onReady(); // NOW proceed with the request
    } else {
      qDebug()
          << "Token refresh returned empty tokens, not proceeding with request";
      // Don't call onReady - this prevents the request from being sent
    }
  });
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
void HTTP::makeAuthorizedGET(const QString &url) {
  QString token = Config::getAccessToken();

  validateSession(token, [this, url]() {
    QString freshToken = Config::getAccessToken();

    QVariantMap headers;
    headers["Authorization"] = "Bearer " + freshToken;

    GET(url, headers);
  });
}

void HTTP::makeAuthorizedPOST(const QString &url, const QByteArray &data) {
  QString token = Config::getAccessToken();

  validateSession(token, [this, url, data]() {
    QString freshToken = Config::getAccessToken();

    QVariantMap headers;
    headers["Authorization"] = "Bearer " + freshToken;

    POST(url, data, headers);
  });
}

void HTTP::makeAuthorizedDELETE(const QString &url) {
  QString token = Config::getAccessToken();

  validateSession(token, [this, url]() {
    QString freshToken = Config::getAccessToken();

    QVariantMap headers;
    headers["Authorization"] = "Bearer " + freshToken;

    DELETE(url, headers);
  });
}

void HTTP::makeAuthorizedPATCH(const QString &url, const QByteArray &data) {
  QString token = Config::getAccessToken();

  validateSession(token, [this, url, data]() {
    QString freshToken = Config::getAccessToken();

    QVariantMap headers;
    headers["Authorization"] = "Bearer " + freshToken;

    PATCH(url, data, headers);
  });
}