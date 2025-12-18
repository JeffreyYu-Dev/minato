qt_add_library(pages STATIC)

set(QT_QML_GENERATE_QMLLS_INI ON)

qt_add_qml_module(pages
    URI "pages"
    VERSION 1.0
    QML_FILES
        main/CalendarContainer.qml
        main/sidebar/MainHeader.qml
        main/sidebar/SidebarContainer.qml
        login/Login.qml
        main/calendar/CustomCalendar.qml
        register/Register.qml
        recovery/Recovery.qml
        main/calendar/views/week/Week.qml
        main/calendar/views/day/Day.qml
        main/sidebar/SidebarCalendar.qml
        main/sidebar/CalendarCategory.qml
        main/calendar/views/month/Month.qml
        main/calendar/views/year/Year.qml
        profile/Profile.qml
        main/rightSidebar/DataSidebar.qml
        main/tools/Tools.qml
)
