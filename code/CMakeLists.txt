cmake_minimum_required(VERSION 3.16)

project(groupUp VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.8 REQUIRED COMPONENTS Quick Core Network )

set(QT_QML_GENERATE_QMLLS_INI ON)
qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(appgroupUp
    main.cpp
    core/utils/useCache.cpp
    appConfig.h
)




qt_add_qml_module(appgroupUp
    URI "groupUp"
    VERSION 1.0
    QML_FILES
        Main.qml
        core/features/auth/auth.cpp
        core/headers/http.h
        core/utils/http.cpp
)

qt_add_resources(appgroupUp "resources"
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
)


add_subdirectory(ui/components/)
add_subdirectory(ui/themes)
add_subdirectory(ui/src)

set_target_properties(appgroupUp PROPERTIES
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appgroupUp
    PRIVATE Qt6::Quick componentsplugin themesplugin srcplugin Qt6::Network
)

include(GNUInstallDirs)
install(TARGETS appgroupUp
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)


set(QT_QML_GENERATE_QMLLS_INI ON)
