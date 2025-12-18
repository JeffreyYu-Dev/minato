
#include <jwtDecoder.h>
#include <qdebug.h>

QJsonObject jwtDecoder::decodePayload(const QString &token) {
  QStringList parts = token.split('.');

  if (parts.size() != 3) {
    qWarning() << "Invalid JWT format";
    return QJsonObject();
  }

  QString payload = parts[1];

  payload = payload.replace('-', '+').replace('_', '/');

  while (payload.length() % 4 != 0) {
    payload.append('=');
  }

  QByteArray decoded = QByteArray::fromBase64(payload.toUtf8());

  QJsonDocument doc = QJsonDocument::fromJson(decoded);
  return doc.object();
}

bool jwtDecoder::isTokenExpired(const QString &token) {
  QJsonObject payload = this->decodePayload(token);

  if (!payload.contains("exp")) {
    return true;
  }

  qint64 expTimestamp = payload["exp"].toInteger();
  qint64 currentTimestamp = QDateTime::currentSecsSinceEpoch();
  bool temp = expTimestamp <= currentTimestamp;
  qDebug() << temp;

  qDebug() << "current timestamp" << expTimestamp;
  return expTimestamp <= currentTimestamp;
}
