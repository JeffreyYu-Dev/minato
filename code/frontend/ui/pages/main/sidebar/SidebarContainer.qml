import Minato 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick.Layouts
import components 1.0
import themes 1.0

Column {
    id: sidebarContainer

    Layout.margins: Themes.m_2

    Auth {
        id: auth
    }

    // USER ACCOUNTS
    Row {
        // TODO: dropdown menu when avatar is clicked
        id: userAccount

        property var user: AppState.user

        padding: Themes.p_2
        spacing: Themes.m_4

        Avatar {
            id: userAvatar

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    windowManager.push(profilePage);
                }
            }

        }

        Column {
            // CustomButton {
            //     text: "Pro Account"
            //     font.pointSize: Themes.text_xs
            //     leftPadding: Themes.p_2
            //     rightPadding: Themes.p_2
            //     topPadding: Themes.p_1
            //     bottomPadding: Themes.p_1
            //     icon {
            //         source: "qrc:assets/icons/rocket.svg"
            //         color: Themes.blue
            //         width: Themes.w_2
            //         height: Themes.h_2
            //     }
            //     background: Rectangle {
            //         color: "transparent"
            //         border.color: Themes.blue
            //         border.width: 0.5
            //         radius: Themes.rounded_sm
            //     }
            // }

            spacing: Themes.w_1

            CustomText {
                text: userAccount.user && userAccount.user.username ? userAccount.user.username : ""
                font.pointSize: Themes.text_sm
                font.weight: Themes.font_bold
            }

        }

    }

    // FOLDER STRUCTURE
    Column {
        // ONE CALENDAR

        property var calendars: AppState.getSidebarCalendars()

        width: parent.width
        spacing: Themes.m_1
        Component.onCompleted: {
            // Auto-select first calendar if none is selected
            if (calendars && calendars.length > 0 && (!AppState.selectedCalendar || AppState.selectedCalendar === "" || AppState.selectedCalendar === "My Calendar")) {
                var firstCalendar = calendars[0];
                var firstCalendarId = firstCalendar.id || firstCalendar.title || "";
                if (firstCalendarId)
                    AppState.setSelectedCalendar(firstCalendarId);

            }
        }
        onCalendarsChanged: {
            // Auto-select first calendar if none is selected
            if (calendars && calendars.length > 0 && (!AppState.selectedCalendar || AppState.selectedCalendar === "" || AppState.selectedCalendar === "My Calendar")) {
                var firstCalendar = calendars[0];
                var firstCalendarId = firstCalendar.id || firstCalendar.title || "";
                if (firstCalendarId)
                    AppState.setSelectedCalendar(firstCalendarId);

            }
        }

        // HEADER AND TOOLS
        MainHeader {
            id: mainHeader
        }

        SidebarCalendar {
            visible: parent.calendars && parent.calendars.length > 0 && parent.calendars[0]
            calendarData: parent.calendars && parent.calendars.length > 0 ? parent.calendars[0] : null
            calendarId: parent.calendars && parent.calendars.length > 0 && parent.calendars[0] ? parent.calendars[0].id : ""
            name: parent.calendars && parent.calendars.length > 0 && parent.calendars[0] ? parent.calendars[0].title : ""
        }

        CustomText {
            text: "Groups / Collaborations"
            font.pointSize: Themes.text_sm
            font.bold: true
            visible: parent.calendars && parent.calendars.length > 1
        }

        Repeater {
            model: parent.calendars && parent.calendars.length > 1 ? parent.calendars.slice(1) : []

            SidebarCalendar {
                calendarData: modelData
                calendarId: modelData.id
                name: modelData.title
            }

        }

    }

}
