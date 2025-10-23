import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

Column {
    property color calendarColour: getCalendarColour()
    property string name
    property string calendarId
    property var calendarData

    function getCalendarColour() {
        return Themes.getRandomColourFromPalette();
    }

    width: parent.width
    spacing: 0

    Rectangle {
        width: parent.width
        height: calendar.height
        color: Qt.rgba(calendarColour.r, calendarColour.g, calendarColour.b, 0.3)
        radius: Themes.rounded_xs

        CustomButton {
            id: calendar

            leftPadding: Themes.p_2
            rightPadding: Themes.p_2
            topPadding: Themes.p_1
            bottomPadding: Themes.p_1
            background: null
            text: name
            palette.buttonText: calendarColour
            font.pointSize: Themes.text_sm

            icon {
                color: calendarColour
                source: "qrc:assets/icons/calendar"
            }

        }

        DropDown {
            id: calendarMenu

            offset: Themes.m_2

            DropDownItem {
                buttonText: "Create category"
                onMenuItemClicked: () => {
                }
            }

            DropDownItem {
                buttonText: "Rename"
            }

            DropDownItem {
                buttonText: "Change colour"
            }

        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onPressed: (mouse) => {
                if (mouse.button === Qt.RightButton)
                    calendarMenu.open();

            }
        }

    }

    Row {
        width: parent.width - 1 - 1 - Themes.m_4
        spacing: Themes.m_1

        // THIS IS A SPACER
        Rectangle {
            height: 1
            width: 1
            color: 'transparent'
        }

        // VERTICAL LINE
        Rectangle {
            height: categories.implicitHeight
            width: 1
            color: Qt.rgba(calendarColour.r, calendarColour.g, calendarColour.b, 0.3)
        }

        Column {
            id: categories

            width: parent.width

            Repeater {
                model: calendarData.categories

                CalendarCategory {
                    name: modelData.title
                    toggled: modelData.enabled
                }

            }

        }

    }

}
