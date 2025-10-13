set(QT_QML_GENERATE_QMLLS_INI ON)
qt_add_library(src STATIC)
qt_add_qml_module(src
    URI "src"
    VERSION 1.0
    QML_FILES sidebar/SidebarContainer.qml
    QML_FILES sidebar/MainHeader.qml
    QML_FILES pages/Login.qml
    QML_FILES pages/Station.qml
)
