// HTTP.h
#ifndef HTTP_H
#define HTTP_H

#include <QJsonDocument>
#include <QJsonObject>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QObject>
#include <QVariantMap>

class HTTP : public QObject {
  Q_OBJECT

public:
  explicit HTTP();
  static HTTP &getInstance() {
    static HTTP instance;
    return instance;
  }

  void GET(const QString &url, const QVariantMap &headers = QVariantMap());
  void POST(const QString &url, const QByteArray &data,
            const QVariantMap &headers = QVariantMap());
  void DELETE(const QString &url, const QVariantMap &headers = QVariantMap());
  void PATCH(const QString &url, const QByteArray &data,
             const QVariantMap &headers = QVariantMap());

  void makeAuthorizedGET(const QString &url);
  void makeAuthorizedPOST(const QString &url, const QByteArray &data);
  void makeAuthorizedDELETE(const QString &url);
  void makeAuthorizedPATCH(const QString &url, const QByteArray &data);

signals:
  // Success signals - now include status code
  void getRequestFinished(const QVariantMap &data, int statusCode);
  void postRequestFinished(const QVariantMap &data, int statusCode);
  void deleteRequestFinished(const QVariantMap &data, int statusCode);
  void patchRequestFinished(const QVariantMap &data, int statusCode);

  // Error signals - now include status code
  void getRequestError(const QVariantMap &error, int statusCode);
  void postRequestError(const QVariantMap &error, int statusCode);
  void deleteRequestError(const QVariantMap &error, int statusCode);
  void patchRequestError(const QVariantMap &error, int statusCode);

private:
  QNetworkAccessManager *networkManager;
};

#endif
