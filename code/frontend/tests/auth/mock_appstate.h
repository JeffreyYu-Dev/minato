#ifndef MOCK_APPSTATE_H
#define MOCK_APPSTATE_H

#include <QVariantList>
#include <QVariantMap>
#include <appState.h>
#include <gmock/gmock.h>

// Mock class for AppState
class MockAppState : public AppState {
public:
  MOCK_METHOD(void, setUser, (QVariantMap userDetails), (override));
  MOCK_METHOD(void, setSidebarCalendars, (QVariantList data), (override));

  // Helper to emit signals
  void emitUserChanged() { emit userChanged(); }

  void emitSidebarCalendarsChanged() { emit sidebarCalendarsChanged(); }
};

#endif // MOCK_APPSTATE_H
