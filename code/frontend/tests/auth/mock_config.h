#ifndef MOCK_CONFIG_H
#define MOCK_CONFIG_H

#include <QString>
#include <config.h>
#include <gmock/gmock.h>

// Since Config is a static class, we'll create a wrapper interface for testing
class IConfig {
public:
  virtual ~IConfig() = default;
  virtual QString getApiUrl() = 0;
  virtual QString getAccessToken() = 0;
  virtual QString getRefreshToken() = 0;
  virtual void storeTokens(const QString &accessToken,
                           const QString &refreshToken) = 0;
  virtual void removeAccessToken() = 0;
  virtual void removeRefreshToken() = 0;
};

class MockConfig : public IConfig {
public:
  MOCK_METHOD(QString, getApiUrl, (), (override));
  MOCK_METHOD(QString, getAccessToken, (), (override));
  MOCK_METHOD(QString, getRefreshToken, (), (override));
  MOCK_METHOD(void, storeTokens,
              (const QString &accessToken, const QString &refreshToken),
              (override));
  MOCK_METHOD(void, removeAccessToken, (), (override));
  MOCK_METHOD(void, removeRefreshToken, (), (override));
};

#endif // MOCK_CONFIG_H
