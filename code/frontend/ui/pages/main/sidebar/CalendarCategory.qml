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
        }

        DropDownItem {
            buttonText: "Change Colour"
        }

        DropDownItem {
            buttonText: "Delete"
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
