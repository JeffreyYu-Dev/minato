#ifndef JWTDECODER_H
#define JWTDECODER_H

#include <QByteArray>
#include <QDateTime>
#include <QJsonDocument>
#include <QJsonObject>

class jwtDecoder {
public:
  QJsonObject decodePayload(const QString &token);
  bool isTokenExpired(const QString &token);
};

#endif
