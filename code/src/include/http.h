#ifndef HTTP_H
#define HTTP_H
#include <QNetworkAccessManager>
#include <QObject>
#include <QString>

QVariantMap jsonToMap(const QByteArray &json);

class HTTP : public QObject {
  Q_OBJECT
public:
  static HTTP &getInstance() {
    static HTTP instance;
    return instance;
  }

  void GET(const QString &url, const QVariantMap &headers = QVariantMap());

  void POST(const QString &url, const QByteArray &data,
            const QVariantMap &headers = QVariantMap());

  void PATCH();

  void DELETE(const QString &url, const QByteArray &data);

private:
  explicit HTTP();
  ~HTTP() = default;
  HTTP(HTTP const &) = delete;
  void operator=(HTTP const &) = delete;

private:
  QNetworkAccessManager *networkManager;

signals:
  void getRequestFinished(const QVariantMap &response);
  void postRequestFinished(const QVariantMap &response);
  void deleteRequestFinished(const QVariantMap &response);
};

#endif
