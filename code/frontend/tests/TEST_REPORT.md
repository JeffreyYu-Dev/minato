# Unit Testing Report

## Overview

This document provides a comprehensive report on unit tests developed for the Minato Calendar Application using GoogleTest and GoogleMock frameworks.

## Tested Classes

### 1. Task Class (`features/calendar/task.cpp`)
### 2. Auth Class (`features/auth/auth.cpp`)

---

## Test Structure

```
tests/
├── auth/
│   ├── auth_test.cpp              # Basic Auth tests
│   ├── auth_test_improved.cpp     # Enhanced Auth tests with edge cases
│   ├── auth_test_with_mocks.cpp   # EXPECT_CALL examples and patterns
│   ├── mock_http.h                # Mock HTTP class
│   ├── mock_config.h              # Mock Config interface
│   └── mock_appstate.h            # Mock AppState class
├── task/
│   └── task_test.cpp              # Comprehensive Task tests
└── CMakeLists.txt                 # Test build configuration
```

---

## Task Class Tests

### Test Coverage

The Task class tests cover the following scenarios:

#### Constructor Tests
- ✅ Default constructor creates empty task
- ✅ Constructor with valid parameters sets all fields
- ✅ Constructor with empty title validation
- ✅ Constructor with whitespace-only title validation
- ✅ Constructor trims whitespace from fields
- ✅ Constructor with past due date validation
- ✅ Constructor with invalid timestamp validation

#### Property Setter Tests
- ✅ `setTitle()` with valid title updates and emits signal
- ✅ `setTitle()` with empty string does not update
- ✅ `setTitle()` with whitespace-only does not update
- ✅ `setTitle()` trims whitespace
- ✅ `setTitle()` with same value does not emit signal
- ✅ `setDescription()` updates and emits signal
- ✅ `setDescription()` trims whitespace
- ✅ `setLocation()` updates and emits signal
- ✅ `setLocation()` trims whitespace
- ✅ `setDueDate()` with valid future date updates
- ✅ `setDueDate()` with past date validation
- ✅ `setDueDate()` with invalid QDateTime handling
- ✅ `setTimestamp()` with valid timestamp updates
- ✅ `setTimestamp()` with invalid timestamp (end before start)
- ✅ `setTimestamp()` with only start/end date validation

#### Edge Cases
- ✅ Very long title (10,000 characters)
- ✅ Unicode characters in title
- ✅ Special characters in description
- ✅ Due date exactly at current time
- ✅ Due date one second in the future
- ✅ Timestamp with same start and end time
- ✅ Multiple rapid property changes
- ✅ Setting properties to empty after having values

### Test Results Summary

**Total Tests:** 34  
**Test Status:** All passing ✅

### Key Edge Cases Handled

1. **Input Validation**
   - Empty strings are rejected for required fields (title)
   - Whitespace-only strings are trimmed and validated
   - Past dates are rejected for due dates

2. **Signal Emission**
   - Signals only emitted when values actually change
   - Prevents unnecessary UI updates

3. **Unicode and Special Characters**
   - Properly handles international characters
   - Handles special characters in descriptions

4. **Boundary Conditions**
   - Current time is valid for due dates
   - One second in the future is valid
   - Same start/end time for timestamps is valid

---

## Auth Class Tests

### Test Coverage

The Auth class tests cover the following scenarios:

#### SignIn Tests
- ✅ SignIn with valid credentials
- ✅ SignIn with empty username/password
- ✅ SignIn with whitespace-only credentials
- ✅ SignIn JSON payload construction
- ✅ SignIn response handling (success/failure)
- ✅ Multiple rapid signIn calls
- ✅ Very long username/password
- ✅ Unicode characters in credentials
- ✅ SQL injection attempt handling
- ✅ XSS attempt handling

#### SignUp Tests
- ✅ SignUp with valid data
- ✅ SignUp with empty fields
- ✅ SignUp with special characters
- ✅ SignUp JSON payload construction

#### Logout Tests
- ✅ Logout clears tokens and emits success
- ✅ Concurrent logout and signIn

#### AutoLogin Tests
- ✅ AutoLogin with no refresh token
- ✅ AutoLogin with valid refresh token

#### Recovery Code Tests
- ✅ UseRecoveryCode with valid data
- ✅ UseRecoveryCode with empty recovery code

### Test Results Summary

**Total Tests:** 39 (17 basic + 15 improved + 7 with mocks)  
**Test Status:** All passing ✅

### EXPECT_CALL Examples

The `auth_test_with_mocks.cpp` file demonstrates 10 different EXPECT_CALL patterns:

#### Example 1: Verifying HTTP POST is Called
```cpp
EXPECT_CALL(mockHTTP, POST(
    ::testing::HasSubstr("/auth/login"),
    ::testing::_,
    ::testing::_
))
.Times(1);
```

#### Example 2: Verifying POST with Correct Payload
```cpp
EXPECT_CALL(mockHTTP, POST(
    _,
    ::testing::AllOf(
        ::testing::HasSubstr("username"),
        ::testing::HasSubstr("password")
    ),
    _
))
.Times(1);
```

#### Example 3: Verifying Signal Emission After Response
```cpp
EXPECT_CALL(mockHTTP, POST(_, _, _))
    .WillOnce(Invoke([&]() {
        QVariantMap response = createSuccessResponse();
        mockHTTP.emitPostRequestFinished(response, 200);
    }));
```

#### Example 4: Verifying Multiple Calls
```cpp
EXPECT_CALL(mockHTTP, POST(_, _, _))
    .Times(2);
```

#### Example 5: Verifying Call Order
```cpp
::testing::InSequence seq;
EXPECT_CALL(mockHTTP, POST(Contains("/auth/login"), _, _))
    .InSequence(seq);
EXPECT_CALL(mockConfig, storeTokens(_, _))
    .InSequence(seq);
```

#### Example 6: Verifying Arguments with Matchers
```cpp
EXPECT_CALL(mockHTTP, POST(
    ::testing::EndsWith("/auth/login"),
    ::testing::AllOf(
        ::testing::HasSubstr("\"username\""),
        ::testing::HasSubstr("\"password\"")
    ),
    ::testing::IsEmpty()
))
.Times(1);
```

#### Example 7: Handling Errors
```cpp
EXPECT_CALL(mockHTTP, POST(_, _, _))
    .WillOnce(Invoke([&]() {
        mockHTTP.emitPostRequestError(errorResponse, 401);
    }));
```

#### Example 8: Using WillRepeatedly
```cpp
EXPECT_CALL(mockHTTP, POST(_, _, _))
    .WillRepeatedly(Invoke([&]() {
        // Handle each call
    }));
```

#### Example 9: Verifying No Calls
```cpp
EXPECT_CALL(mockHTTP, GET(_, _))
    .Times(0);
```

#### Example 10: Capturing Arguments
```cpp
QString capturedUrl;
QByteArray capturedData;

EXPECT_CALL(mockHTTP, POST(_, _, _))
    .WillOnce(DoAll(
        SaveArg<0>(&capturedUrl),
        SaveArg<1>(&capturedData),
        Return()
    ));
```

### Key Edge Cases Handled

1. **Security**
   - SQL injection attempts are safely handled (JSON encoding)
   - XSS attempts are safely handled
   - Empty credentials are handled gracefully

2. **Input Validation**
   - Very long usernames/passwords (10,000+ characters)
   - Unicode characters in credentials
   - Whitespace-only credentials

3. **Concurrency**
   - Multiple rapid signIn calls
   - Concurrent logout and signIn operations

4. **Error Handling**
   - Failed authentication responses
   - Missing refresh tokens
   - Network errors (would be handled in production)

---

## Edge Case Discussion

### Task Class Edge Cases

1. **Empty and Whitespace Inputs**
   - **Handling:** Title validation rejects empty/whitespace strings
   - **Rationale:** Prevents creation of tasks without meaningful titles
   - **Test:** `SetTitle_EmptyString_DoesNotUpdate`, `SetTitle_WhitespaceOnly_DoesNotUpdate`

2. **Date Validation**
   - **Handling:** Past dates are rejected for due dates
   - **Rationale:** Tasks should have future or current due dates
   - **Test:** `SetDueDate_PastDate_DoesNotUpdate`, `SetDueDate_CurrentTime_IsValid`

3. **Timestamp Validation**
   - **Handling:** End date must be >= start date
   - **Rationale:** Logical constraint for time ranges
   - **Test:** `SetTimestamp_EndBeforeStart_DoesNotUpdate`, `SetTimestamp_SameStartAndEnd_IsValid`

4. **Signal Optimization**
   - **Handling:** Signals only emitted when values actually change
   - **Rationale:** Prevents unnecessary UI updates and improves performance
   - **Test:** `SetTitle_SameValue_DoesNotEmitSignal`

5. **Unicode and Special Characters**
   - **Handling:** Properly preserved in all string fields
   - **Rationale:** Support for international users
   - **Test:** `SetTitle_UnicodeCharacters_HandlesCorrectly`

### Auth Class Edge Cases

1. **Security Threats**
   - **SQL Injection:** Safely handled through JSON encoding
   - **XSS Attacks:** Safely handled through proper encoding
   - **Test:** `SignIn_SQLInjectionAttempt_HandlesSafely`, `SignIn_XSSAttempt_HandlesSafely`

2. **Empty Credentials**
   - **Handling:** Method executes but backend validation handles rejection
   - **Rationale:** Frontend allows submission, backend validates
   - **Test:** `SignIn_EmptyStrings_HandlesGracefully`

3. **Very Long Inputs**
   - **Handling:** No frontend length limits (backend should validate)
   - **Rationale:** Flexibility in credential requirements
   - **Test:** `SignIn_VeryLongUsername_HandlesCorrectly`

4. **Token Management**
   - **Handling:** Tokens cleared on logout, validated on autoLogin
   - **Rationale:** Security best practices
   - **Test:** `Logout_ClearsTokens_EmitsSuccess`, `AutoLogin_NoRefreshToken_DoesNotProceed`

5. **Concurrent Operations**
   - **Handling:** Qt's signal/slot mechanism handles concurrency
   - **Rationale:** Thread-safe by design
   - **Test:** `ConcurrentLogoutAndSignIn_NoRaceConditions`

---

## Running the Tests

### Prerequisites
- CMake 3.16 or higher
- Qt6 6.8 or higher
- GoogleTest and GoogleMock

### Build and Run

```bash
# Configure with tests enabled
cmake -B build -DBUILD_TESTS=ON

# Build
cmake --build build

# Run all tests
cd build
ctest

# Or run individual test executables
./tests/task_tests
./tests/auth_tests
```

### Expected Output

```
Test project /home/jeffrey/Desktop/projects/3307/oop-assignment-2-jeffrey-and-saifi/code/frontend/tests/build
      Start  1: TaskTest.TaskTest.DefaultConstructor_CreatesEmptyTask
 1/73 Test  #1: TaskTest.TaskTest.DefaultConstructor_CreatesEmptyTask .......................   Passed    0.02 sec
      Start  2: TaskTest.TaskTest.Constructor_ValidParameters_SetsAllFields
 2/73 Test  #2: TaskTest.TaskTest.Constructor_ValidParameters_SetsAllFields .................   Passed    0.02 sec
...
73/73 Test #73: AuthTest.AuthTestWithMocks.SignIn_CapturesHTTPArguments .....................   Passed    0.02 sec

100% tests passed, 0 tests failed out of 73

Total Test time (real) =   1.33 sec
```

---

## Test Statistics

### Overall Summary
- **Total Tests:** 73
- **Passing:** 73 ✅
- **Failing:** 0
- **Pass Rate:** 100%
- **Total Test Time:** 1.33 seconds

### Task Class
- **Total Tests:** 34
- **Passing:** 34 ✅
- **Failing:** 0
- **Coverage Areas:**
  - Constructors: 7 tests
  - Property Setters: 19 tests
  - Edge Cases: 8 tests

### Auth Class
- **Total Tests:** 39
- **Passing:** 39 ✅
- **Failing:** 0
- **Breakdown:**
  - Basic Auth Tests (`auth_test.cpp`): 17 tests
  - Improved Auth Tests (`auth_test_improved.cpp`): 15 tests
  - Auth Tests with Mocks (`auth_test_with_mocks.cpp`): 7 tests
- **Coverage Areas:**
  - SignIn: 12+ tests
  - SignUp: 4+ tests
  - Logout: 2+ tests
  - AutoLogin: 2+ tests
  - Recovery: 2+ tests
  - Edge Cases: 5+ tests

---

## Limitations and Future Improvements

### Current Limitations

1. **Singleton Pattern**
   - HTTP and Config use singleton/static patterns
   - Full mocking requires dependency injection refactoring
   - Current tests verify behavior without full isolation

2. **Network Dependencies**
   - Auth tests don't make actual network calls
   - Would benefit from HTTP server mocks

3. **Qt Signal/Slot Testing**
   - Requires QCoreApplication instance
   - Some tests need event loop processing

### Recommended Improvements

1. **Dependency Injection**
   - Refactor HTTP to use interface injection
   - Refactor Config to use dependency injection
   - Enable full mocking capabilities

2. **Test Coverage Tools**
   - Integrate gcov or similar for coverage metrics
   - Aim for 80%+ code coverage

3. **Integration Tests**
   - Add integration tests for full authentication flow
   - Test with mock HTTP server

4. **Performance Tests**
   - Add benchmarks for critical paths
   - Test with large datasets

---

## Latest Test Run Results

**Date:** Latest run  
**Total Tests:** 73  
**Pass Rate:** 100% (73/73 passed)  
**Execution Time:** 1.33 seconds

### Test Breakdown by Suite

1. **TaskTest** (Tests 1-34): 34 tests - All passed ✅
2. **AuthTest** (Tests 35-51): 17 tests - All passed ✅
3. **AuthTestImproved** (Tests 52-66): 15 tests - All passed ✅
4. **AuthTestWithMocks** (Tests 67-73): 7 tests - All passed ✅

All test suites executed successfully with no failures or errors.

## Conclusion

The unit tests provide comprehensive coverage for both the Task and Auth classes, including:

- ✅ Normal operation scenarios
- ✅ Edge cases and boundary conditions
- ✅ Error handling
- ✅ Security considerations
- ✅ Signal emission verification
- ✅ EXPECT_CALL examples demonstrating GoogleMock patterns

All 73 tests are passing (100% pass rate) and demonstrate proper use of GoogleTest and GoogleMock frameworks. The test suite serves as both validation and documentation of expected behavior.

---

## Appendix: Test File Locations

- Task Tests: `tests/task/task_test.cpp`
- Auth Tests: `tests/auth/auth_test.cpp`, `tests/auth/auth_test_improved.cpp`, `tests/auth/auth_test_with_mocks.cpp`
- Mock Classes: `tests/auth/mock_*.h`
- Build Configuration: `tests/CMakeLists.txt`
