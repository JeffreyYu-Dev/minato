import Minato 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

RowLayout {
    id: calendarContainer

    property bool openRightSideBar: false

    spacing: 0

    CalendarController {
        id: calendarController
    }

    SidebarContainer {
        Layout.preferredWidth: 200
        Layout.fillHeight: true
    }

    RowLayout {
        Layout.margins: Themes.m_2
        Layout.leftMargin: Themes.m_0
        Layout.preferredHeight: parent.height
        Layout.preferredWidth: parent.width

        ColumnLayout {
            Layout.preferredHeight: parent.height
            Layout.preferredWidth: parent.width

            // TOOLS
            Tools {
            }

            // CALENDAR
            Rectangle {
                radius: Themes.rounded_sm
                Layout.fillHeight: true
                Layout.fillWidth: true
                color: Themes.base

                CustomCalendar {
                }

            }

        }

    }

    // right sidebar
    DataSidebar {
        Layout.margins: Themes.m_2
        Layout.leftMargin: Themes.m_0
        sidebarWidth: calendarContainer.openRightSideBar ? Math.max(app.width / 7, 200) : 0
        visible: Layout.preferredWidth > 0

        Behavior on Layout.preferredWidth {
            NumberAnimation {
                duration: Themes.duration_75
                easing.type: Easing.InOutQuad
            }

        }

    }

}
