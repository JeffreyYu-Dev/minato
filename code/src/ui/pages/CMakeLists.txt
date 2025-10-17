qt_add_library(pages STATIC)

set(QT_QML_GENERATE_QMLLS_INI ON)

qt_add_qml_module(pages
    URI "pages"
    VERSION 1.0
    QML_FILES
        calendar/Calendar.qml
        calendar/sidebar/MainHeader.qml
        calendar/sidebar/SidebarContainer.qml
        login/Login.qml
        login/LoginButton.qml
        register/Register.qml
)
