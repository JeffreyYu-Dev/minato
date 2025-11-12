cmake_minimum_required(VERSION 3.16)

project(Minato VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.8 REQUIRED COMPONENTS Quick Core Network )

set(QT_QML_GENERATE_QMLLS_INI ON)
qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(appMinato
    main.cpp

)


qt_add_qml_module(appMinato
    URI "Minato"
    VERSION 1.0
    QML_FILES
        Main.qml

    SOURCES
        utils/cache.cpp
        include/cache.h
        features/auth/auth.cpp
        utils/http.cpp
        include/auth.h
        include/http.h
        include/appState.h
        state/appState.cpp
        include/calendarController.h
        features/calendar/calendarController.cpp
        include/event.h
        features/calendar/event.cpp
        include/task.h
        features/calendar/task.cpp
        include/timestamp.h
        features/calendar/timestamp.cpp
        include/profile.h
        features/profile/profile.cpp

)

qt_add_resources(appMinato "resources"
    PREFIX "/assets"
    BASE ui/assets
    FILES
        ui/assets/fonts/JetBrainsMono/ttf/JetBrainsMono.ttf
        ui/assets/icons/calendar.svg
        ui/assets/icons/clock.svg
        ui/assets/icons/import.svg
        ui/assets/icons/menu.svg
        ui/assets/icons/rocket.svg
        ui/assets/icons/settings.svg
        ui/assets/icons/square-pen.svg
        ui/assets/icons/triangle-alert.svg
        ui/assets/icons/upload.svg
        ui/assets/icons/plus.svg
        ui/assets/icons/trash.svg
)

add_subdirectory(ui/components/)
add_subdirectory(ui/themes)
add_subdirectory(ui/pages)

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
    PRIVATE Qt6::Quick componentsplugin themesplugin pagesplugin Qt6::Network
)

include(GNUInstallDirs)
install(TARGETS appMinato
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)




set(QT_QML_GENERATE_QMLLS_INI ON)
