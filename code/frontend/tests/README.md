# Unit Tests for Minato Calendar Application

This directory contains comprehensive unit tests for the Minato Calendar Application using GoogleTest and GoogleMock.

## Test Structure

```
tests/
├── auth/                          # Authentication tests
│   ├── auth_test.cpp              # Basic Auth class tests
│   ├── auth_test_improved.cpp     # Enhanced tests with edge cases
│   ├── auth_test_with_mocks.cpp   # EXPECT_CALL examples
│   ├── mock_http.h                # Mock HTTP interface
│   ├── mock_config.h              # Mock Config interface
│   └── mock_appstate.h            # Mock AppState class
├── task/                          # Task class tests
│   └── task_test.cpp              # Comprehensive Task tests
├── CMakeLists.txt                 # Test build configuration
├── TEST_REPORT.md                 # Detailed test report
└── README.md                      # This file
```

## Prerequisites

- CMake 3.16 or higher
- Qt6 6.8 or higher (Core, Network, Test components)
- GoogleTest and GoogleMock libraries
- C++ compiler with C++17 support

## Building the Tests

### Option 1: Build tests with main project

```bash
cd /path/to/frontend
cmake -B build -DBUILD_TESTS=ON
cmake --build build
```

### Option 2: Build tests separately

```bash
cd /path/to/frontend/tests
cmake -B build
cmake --build build
```

## Running the Tests

### Run all tests using CTest

```bash
cd build
ctest --output-on-failure
```

### Run individual test executables

```bash
# Task tests
./build/tests/task_tests

# Auth tests
./build/tests/auth_tests
```

### Run with verbose output

```bash
./build/tests/task_tests --gtest_color=yes
./build/tests/auth_tests --gtest_color=yes
```

### Run specific test cases

```bash
# Run only tests matching a pattern
./build/tests/task_tests --gtest_filter=TaskTest.SetTitle*

# Run a specific test
./build/tests/task_tests --gtest_filter=TaskTest.SetTitle_ValidTitle_UpdatesAndEmitsSignal
```

## Test Coverage

### Task Class Tests (35 tests)

- Constructor validation
- Property setters with validation
- Signal emission verification
- Edge cases (empty strings, whitespace, unicode, etc.)
- Boundary conditions (dates, timestamps)

### Auth Class Tests (25+ tests)

- SignIn/SignUp operations
- Logout functionality
- AutoLogin with token validation
- Recovery code handling
- Security edge cases (SQL injection, XSS)
- Input validation (empty, whitespace, unicode)

## EXPECT_CALL Examples

The `auth_test_with_mocks.cpp` file contains 10 comprehensive examples demonstrating:

1. Verifying HTTP POST is called with correct URL
2. Verifying POST with correct JSON payload
3. Verifying signal emission after HTTP response
4. Verifying multiple calls
5. Verifying call order
6. Verifying arguments with matchers
7. Handling errors
8. Using WillRepeatedly
9. Verifying no calls are made
10. Capturing arguments with SaveArg

## Edge Cases Tested

### Task Class
- Empty and whitespace-only inputs
- Past date validation
- Invalid timestamp ranges
- Unicode and special characters
- Very long strings (10,000+ characters)
- Signal optimization (no duplicate emissions)

### Auth Class
- SQL injection attempts
- XSS attack attempts
- Empty credentials
- Very long usernames/passwords
- Unicode characters
- Concurrent operations
- Token management edge cases

## Test Results

All tests are currently passing. See `TEST_REPORT.md` for detailed results and discussion.


### Qt6 not found

Ensure Qt6 is properly installed and `CMAKE_PREFIX_PATH` is set:

```bash
export CMAKE_PREFIX_PATH=/path/to/qt6
cmake -B build -DBUILD_TESTS=ON
```
```
## See Also

- `TEST_REPORT.md` - Comprehensive test report with results and discussion
- Main project README for overall project information
