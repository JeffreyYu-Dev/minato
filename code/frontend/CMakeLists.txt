cmake_minimum_required(VERSION 3.16)

project(Minato VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.8 REQUIRED COMPONENTS Quick Core Network )

set(QT_QML_GENERATE_QMLLS_INI ON)
qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(appMinato
    main.cpp
    ui/components/componentsplugin_init.cpp
    ui/themes/themesplugin_init.cpp
    ui/pages/pagesplugin_init.cpp
)




qt_add_qml_module(appMinato
    URI "Minato"
    VERSION 1.0
    QML_FILES
        Main.qml

    SOURCES
        features/auth/auth.cpp
        utils/http.cpp
        include/auth.h
        include/http.h
        include/appState.h
        state/appState.cpp
        include/calendarController.h
        features/calendar/calendarController.cpp
        features/calendar/event.cpp
        features/calendar/task.cpp
        features/calendar/timestamp.cpp
        include/event.h
        include/task.h
        include/timestamp.h
        include/profile.h
        include/jwtDecoder.h
        include/config.h
        include/conflictDetector.h
        utils/jwtDecoder.cpp
        features/profile/profile.cpp
        config/config.cpp
        features/calendar/conflictDetector.cpp
        

)

file(GLOB ICONS CONFIGURE_DEPENDS ui/assets/icons/*.svg)

qt_add_resources(appMinato "resources"
    PREFIX "/assets"
    BASE ui/assets
    FILES
        ui/assets/fonts/JetBrainsMono/ttf/JetBrainsMono.ttf
        ${ICONS}
)

add_subdirectory(ui/components/)
add_subdirectory(ui/themes)
add_subdirectory(ui/pages)

# Add tests subdirectory (only if building tests)
option(BUILD_TESTS "Build unit tests" ON)
if(BUILD_TESTS)
    find_package(GTest QUIET)
    find_package(GMock QUIET)
    if(GTest_FOUND AND GMock_FOUND)
        add_subdirectory(tests)
    endif()
endif()

target_include_directories(appMinato
    PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/include()
)

set_target_properties(appMinato PROPERTIES
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appMinato
    PRIVATE Qt6::Quick componentsplugin themesplugin pagesplugin componentsplugin_init themesplugin_init pagesplugin_init Qt6::Network
)

include(GNUInstallDirs)
install(TARGETS appMinato
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)




set(QT_QML_GENERATE_QMLLS_INI ON)
