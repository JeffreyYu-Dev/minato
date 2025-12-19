# CMakeLists.txt for unit tests
cmake_minimum_required(VERSION 3.16)

# Find GoogleTest (which includes GoogleMock)
# GoogleMock is included with GoogleTest, not a separate package
find_package(GTest QUIET)
if(NOT GTest_FOUND)
    # Fallback: use FetchContent to download GTest if not found
    include(FetchContent)
    FetchContent_Declare(
        googletest
        GIT_REPOSITORY https://github.com/google/googletest.git
        GIT_TAG v1.14.0
    )
    # For Windows: Prevent overriding the parent project's compiler/linker settings
    set(gtest_force_shared_crt ON CACHE BOOL "" FORCE)
    FetchContent_MakeAvailable(googletest)
    set(GTEST_FOUND TRUE)
    set(GMOCK_FOUND TRUE)
endif()

# Find Qt6 for QCoreApplication and QML
find_package(Qt6 6.8 REQUIRED COMPONENTS Core Network Qml Test)

# Enable testing
enable_testing()

# Include directories
include_directories(
    ${CMAKE_CURRENT_SOURCE_DIR}/../include
    ${CMAKE_CURRENT_SOURCE_DIR}/../features
    ${CMAKE_CURRENT_SOURCE_DIR}/../utils
    ${CMAKE_CURRENT_SOURCE_DIR}/../config
    ${CMAKE_CURRENT_SOURCE_DIR}/../state
)

# Task Tests
add_executable(task_tests
    task/task_test.cpp
    ../features/calendar/task.cpp
    ../features/calendar/timestamp.cpp
    ../include/task.h
)

# Enable Qt's automoc for Task class
set_target_properties(task_tests PROPERTIES
    AUTOMOC ON
)

target_link_libraries(task_tests
    PRIVATE
    Qt6::Core
    Qt6::Qml
    Qt6::Test
)

# Link GTest/GMock - handle both find_package and FetchContent cases
if(TARGET GTest::gtest)
    target_link_libraries(task_tests PRIVATE GTest::gtest GTest::gtest_main GTest::gmock)
elseif(TARGET gtest)
    target_link_libraries(task_tests PRIVATE gtest gtest_main gmock)
else()
    message(FATAL_ERROR "GoogleTest not found and could not be downloaded")
endif()

# Auth Tests
add_executable(auth_tests
    auth/auth_test.cpp
    auth/auth_test_improved.cpp
    auth/auth_test_with_mocks.cpp
    ../features/auth/auth.cpp
    ../utils/http.cpp
    ../config/config.cpp
    ../state/appState.cpp
    ../utils/jwtDecoder.cpp
    ../include/auth.h
    ../include/http.h
    ../include/appState.h
)

# Enable Qt's automoc for Auth, HTTP, and AppState classes
set_target_properties(auth_tests PROPERTIES
    AUTOMOC ON
)

target_link_libraries(auth_tests
    PRIVATE
    Qt6::Core
    Qt6::Network
    Qt6::Qml
    Qt6::Test
)

# Link GTest/GMock - handle both find_package and FetchContent cases
if(TARGET GTest::gtest)
    target_link_libraries(auth_tests PRIVATE GTest::gtest GTest::gtest_main GTest::gmock)
elseif(TARGET gtest)
    target_link_libraries(auth_tests PRIVATE gtest gtest_main gmock)
else()
    message(FATAL_ERROR "GoogleTest not found and could not be downloaded")
endif()

# Add tests to CTest with GoogleTest discovery
# This allows CTest to see individual test cases, not just executables
include(GoogleTest)
gtest_discover_tests(task_tests
    TEST_PREFIX "TaskTest."
    PROPERTIES TIMEOUT 60
)
gtest_discover_tests(auth_tests
    TEST_PREFIX "AuthTest."
    PROPERTIES TIMEOUT 60
)
