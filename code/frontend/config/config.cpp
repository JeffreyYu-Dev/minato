#include <config.h>
#include <qdebug.h>

Config::Config() {}

QSettings Config::settings("config.ini", QSettings::IniFormat);

QString Config::getApiUrl() {
  return settings.value("api/url", "http://localhost:3000").toString();
}
qint32 Config::getWindowWidth() {

  return settings.value("window/width").toInt();
}
qint32 Config::getWindowHeight() {
  return settings.value("window/height").toInt();
}

QString Config::getDefaultTheme() {
  return settings.value("ui/defaultTheme", "Mocha").toString();
}

QString Config::getAccessToken() {
  QString token = settings.value(Config::getAccessTokenKey()).toString();
  qDebug() << "THIS IS THE TOKEN" + token;
  return settings.value(Config::getAccessTokenKey()).toString();
}

QString Config::getRefreshToken() {
  QString token = settings.value(Config::getRefreshTokenKey()).toString();
  qDebug() << "THIS IS THE RESFRESH TOKEN" << token;
  qDebug() << "refresh token key" << Config::getRefreshTokenKey();
  return token;
}

QString Config::getRefreshTokenKey() {
  qDebug() << settings.value("storage_keys/refreshTokenKey").toString();
  return settings.value("storage_keys/refreshTokenKey").toString();
}
QString Config::getAccessTokenKey() {
  return settings.value("storage_keys/accessTokenKey").toString();
}

void Config::removeRefreshToken() {
  settings.remove(Config::getRefreshTokenKey());
}

void Config::removeAccessToken() {
  settings.remove(Config::getAccessTokenKey());
}

void Config::storeTokens(const QString &accessToken,
                         const QString &refreshToken) {
  qDebug() << "storing token" + accessToken;
  settings.setValue(Config::getAccessTokenKey(), accessToken);
  settings.setValue(Config::getRefreshTokenKey(), refreshToken);
}

QString Config::getAppName() { return settings.value("app/name").toString(); }
