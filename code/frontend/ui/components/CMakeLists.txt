qt_add_library(components STATIC)

set(QT_QML_GENERATE_QMLLS_INI ON)



qt_add_qml_module(components
    URI "components"
    VERSION 1.0
    QML_FILES
        profile/Avatar.qml
        text/CustomText.qml
        inputs/CustomButton.qml
        inputs/SignInOrUpButton.qml
        dropdown/DropDown.qml
        dropdown/DropDownItem.qml
        popover/Popover.qml
        modal/Modal.qml
        modal/DialogCard.qml
)
