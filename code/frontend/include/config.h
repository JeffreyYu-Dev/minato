#ifndef CONFIG_H
#define CONFIG_H

#include <QSettings>
#include <QString>

class Config {
private:
  static QSettings settings;
  static QString getRefreshTokenKey();
  static QString getAccessTokenKey();

public:
  Config();
  static QString getApiUrl();
  static qint32 getWindowWidth();
  static qint32 getWindowHeight();
  static QString getDefaultTheme();
  static void removeRefreshToken();
  static void removeAccessToken();
  static QString getAccessToken();
  static QString getRefreshToken();
  static QString getAppName();
  static void storeTokens(const QString &accessToken,
                          const QString &accessRefreshToken);
};

#endif