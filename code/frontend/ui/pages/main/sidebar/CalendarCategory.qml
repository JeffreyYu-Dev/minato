import Minato 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

Item {
    property string name: ""
    property bool toggled: false
    // HAS TO BE STRING if data type color defaults null or "" to black
    property string colour
    property string categoryId: ""
    property string calendarId: ""

    signal categoryToggleRequested(string calendarId, string categoryId, bool toggled)

    function toggleCategory() {
        toggled = !toggled;
        categoryToggleRequested(calendarId, categoryId, toggled);
    }

    Component.onCompleted: {
        if (colour == "")
            colour = Themes.getRandomColourFromPalette();

    }
    width: parent.width
    height: text.implicitHeight

    CalendarController {
        id: calendarController

        onRenameCategorySuccess: (success) => {
            if (success) {
                renameCategoryPopup.close();
            }
        }

        onUpdateCategoryColourSuccess: (success) => {
            if (success) {
                changeColourPopup.close();
            }
        }

        onDeleteCategorySuccess: (success) => {
            if (success) {
                deleteCategoryPopup.close();
            }
        }
    }

    Modal {
        id: renameCategoryPopup

        property string newName: name

        width: Math.min(parent.width * 0.4, 600)

        onAboutToShow: {
            newName = name;
            renameInput.text = name;
            renameInput.forceActiveFocus();
        }

        onClosed: {
            newName = name;
            renameInput.text = name;
        }

        ColumnLayout {
            width: parent.width
            spacing: Themes.m_4

            Column {
                Layout.fillWidth: true
                spacing: Themes.m_2

                Label {
                    width: parent.width
                    text: qsTr("Rename Category")
                    font.family: Themes.defaultFont
                    font.pointSize: Themes.text_base
                    color: Themes.text
                    font.weight: Themes.font_bold
                }

                TextField {
                    id: renameInput

                    width: parent.width
                    text: name
                    placeholderText: qsTr("Category name")
                    font.family: Themes.defaultFont
                    font.pointSize: Themes.text_base
                    color: Themes.lavender
                    padding: Themes.p_2
                    placeholderTextColor: Themes.subtext0
                    onTextEdited: (text) => {
                        renameCategoryPopup.newName = this.text;
                    }

                    background: Rectangle {
                        radius: Themes.rounded_sm
                        border.color: Themes.surface0
                        color: "transparent"
                    }
                }
            }

            RowLayout {
                spacing: Themes.m_2

                CustomButton {
                    text: "Rename"
                    enabled: renameCategoryPopup.newName && renameCategoryPopup.newName !== name
                    onClicked: {
                        calendarController.renameCategory(calendarId, categoryId, renameCategoryPopup.newName);
                    }
                }

                CustomButton {
                    text: "Cancel"
                    onClicked: {
                        renameCategoryPopup.close();
                    }
                }
            }
        }
    }

    Modal {
        id: changeColourPopup

        property color selectedColour: colour ? Qt.color(colour) : Themes.getColourPalette()[0]

        width: Math.min(parent.width * 0.4, 600)

        onAboutToShow: {
            selectedColour = colour ? Qt.color(colour) : Themes.getColourPalette()[0];
        }

        onClosed: {
            selectedColour = colour ? Qt.color(colour) : Themes.getColourPalette()[0];
        }

        ColumnLayout {
            width: parent.width
            spacing: Themes.m_4

            Column {
                Layout.fillWidth: true
                spacing: Themes.m_2

                Label {
                    text: qsTr("Change Colour")
                    font.family: Themes.defaultFont
                    font.pointSize: Themes.text_base
                    color: Themes.text
                    font.weight: Themes.font_bold
                }

                Row {
                    spacing: Themes.m_2

                    Repeater {
                        model: Themes.getColourPalette()

                        Rectangle {
                            width: Themes.w_4
                            height: Themes.h_4
                            radius: Themes.rounded_full
                            color: changeColourPopup.selectedColour === modelData ? modelData : Qt.rgba(modelData.r, modelData.g, modelData.b, 0.2)

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    changeColourPopup.selectedColour = modelData;
                                }
                            }
                        }
                    }
                }
            }

            RowLayout {
                spacing: Themes.m_2

                CustomButton {
                    text: "Change"
                    enabled: {
                        var currentColour = colour ? Qt.color(colour) : Themes.getColourPalette()[0];
                        return changeColourPopup.selectedColour.toString() !== currentColour.toString();
                    }
                    onClicked: {
                        calendarController.updateCategoryColour(calendarId, categoryId, changeColourPopup.selectedColour);
                    }
                }

                CustomButton {
                    text: "Cancel"
                    onClicked: {
                        changeColourPopup.close();
                    }
                }
            }
        }
    }

    Modal {
        id: deleteCategoryPopup

        width: Math.min(parent.width * 0.4, 600)

        ColumnLayout {
            width: parent.width
            spacing: Themes.m_4

            CustomText {
                Layout.fillWidth: true
                text: qsTr("Are you sure you want to delete this category?")
                font.pointSize: Themes.text_base
                color: Themes.text
                wrapMode: Text.Wrap
            }

            RowLayout {
                spacing: Themes.m_2

                CustomButton {
                    text: "Delete"
                    onClicked: {
                        calendarController.deleteCategory(calendarId, categoryId);
                    }
                }

                CustomButton {
                    text: "Cancel"
                    onClicked: {
                        deleteCategoryPopup.close();
                    }
                }
            }
        }
    }

    Rectangle {
        id: background

        anchors.fill: parent
        color: hoverHandler.hovered ? Qt.rgba(Themes.surface0.r, Themes.surface0.g, Themes.surface0.b, 0.3) : "transparent"
        radius: Themes.rounded_sm

        HoverHandler {
            id: hoverHandler
        }

    }

    DropDown {
        id: categoryMenu

        offset: Themes.m_2

        Column {
            width: parent.width

            CustomText {
                text: name
                color: colour
                padding: Themes.p_1
                leftPadding: Themes.p_2
                rightPadding: Themes.p_2

                font {
                    pointSize: Themes.base
                }

            }

            Rectangle {
                width: parent.width
                height: 1
                color: Themes.surface0
            }

        }

        DropDownItem {
            buttonText: "Rename"
            onMenuItemClicked: () => {
                renameCategoryPopup.open();
            }
        }

        DropDownItem {
            buttonText: "Change Colour"
            onMenuItemClicked: () => {
                changeColourPopup.open();
            }
        }

        DropDownItem {
            buttonText: "Delete"
            onMenuItemClicked: () => {
                deleteCategoryPopup.open();
            }
        }

    }

    RowLayout {
        anchors.fill: parent
        anchors.rightMargin: Themes.m_1

        CustomText {
            id: text

            padding: Themes.p_1
            text: parent.parent.name
            font.pointSize: Themes.text_sm
            opacity: toggled ? 1 : 0.3
            font.strikeout: !toggled
        }

        Item {
            Layout.fillWidth: true
        }

        Rectangle {
            width: Themes.w_2
            height: Themes.w_2
            radius: Themes.rounded_full
            color: colour
        }

    }

    MouseArea {
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        anchors.fill: parent
        onPressed: (mouse) => {
            if (mouse.button === Qt.RightButton)
                categoryMenu.open();
            else
                parent.toggleCategory();
        }
    }

}
