#ifndef MOCK_HTTP_H
#define MOCK_HTTP_H

#include <QByteArray>
#include <QString>
#include <QVariantMap>
#include <gmock/gmock.h>
#include <http.h>

/**
 * Mock HTTP Interface
 *
 * Note: Since HTTP uses a singleton pattern and non-virtual methods,
 * full mocking requires refactoring to use dependency injection.
 *
 * This mock interface demonstrates the pattern that would be used
 * if HTTP were refactored to use an interface.
 */

// Interface for HTTP operations (would be used with dependency injection)
class IHTTP {
public:
  virtual ~IHTTP() = default;
  virtual void POST(const QString &url, const QByteArray &data,
                    const QVariantMap &headers = QVariantMap()) = 0;
  virtual void GET(const QString &url,
                   const QVariantMap &headers = QVariantMap()) = 0;
  virtual void DELETE(const QString &url,
                      const QVariantMap &headers = QVariantMap()) = 0;
  virtual void PATCH(const QString &url, const QByteArray &data,
                     const QVariantMap &headers = QVariantMap()) = 0;

  // Signals would be part of the interface
  // (In Qt, signals are handled differently, but this shows the concept)
};

// Mock implementation of HTTP interface
class MockHTTP : public IHTTP {
public:
  MOCK_METHOD(void, POST,
              (const QString &url, const QByteArray &data,
               const QVariantMap &headers),
              (override));
  MOCK_METHOD(void, GET, (const QString &url, const QVariantMap &headers),
              (override));
  MOCK_METHOD(void, DELETE, (const QString &url, const QVariantMap &headers),
              (override));
  MOCK_METHOD(void, PATCH,
              (const QString &url, const QByteArray &data,
               const QVariantMap &headers),
              (override));
};

// Helper class to extend HTTP for testing (if needed)
// This would allow emitting signals in tests
class TestableHTTP : public HTTP {
public:
  // Helper methods to emit signals for testing
  void emitPostRequestFinished(const QVariantMap &data, int statusCode) {
    emit postRequestFinished(data, statusCode);
  }

  void emitPostRequestError(const QVariantMap &error, int statusCode) {
    emit postRequestError(error, statusCode);
  }

  void emitGetRequestFinished(const QVariantMap &data, int statusCode) {
    emit getRequestFinished(data, statusCode);
  }

  void emitGetRequestError(const QVariantMap &error, int statusCode) {
    emit getRequestError(error, statusCode);
  }
};

#endif // MOCK_HTTP_H
