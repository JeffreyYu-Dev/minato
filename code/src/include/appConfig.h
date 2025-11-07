#ifndef APPCONFIG_H
#define APPCONFIG_H

#include <QString>

class AppConfig {
public:
  AppConfig() = delete; // Static only

  // App Info
  static QString appName() { return "Minato"; }
  static QString organization() { return "Jeffrey"; }
  static QString version() { return "1.0.0"; }

  // Storage Keys
  struct Keys {
    static QString jwtToken() { return "jwt_token"; }
    static QString username() { return "username"; }
    static QString userId() { return "user_id"; }
    static QString theme() { return "theme"; }
  };

  // API
  struct API {
    static QString baseUrl() { return "https://api.example.com"; }
    static int timeout() { return 30000; }
    static QString version() { return "v1"; }
  };

  // UI
  struct UI {
    static int minWidth() { return 800; }
    static int minHeight() { return 600; }
    static QString defaultTheme() { return "Mocha"; }
  };
};

#endif // APPCONFIG_H
