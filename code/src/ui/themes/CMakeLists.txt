qt_add_library(themes STATIC)

set_source_files_properties(Themes.qml
    PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

set(QT_QML_GENERATE_QMLLS_INI ON)

qt_add_qml_module(themes
    URI "themes"
    VERSION 1.0
    QML_FILES
        Themes.qml
)
