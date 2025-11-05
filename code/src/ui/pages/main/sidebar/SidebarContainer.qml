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

        property var user: AppState.getUser()

        padding: Themes.p_2
        spacing: Themes.m_4

        Avatar {
            id: userAvatar

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    // windowManager.push(profilePage);
                    console.log("Avatar clicked");
                    auth.logout();
                }
            }

        }

        Column {
            spacing: Themes.w_1

            CustomText {
                text: userAccount.user.username
                font.pointSize: Themes.text_sm
                font.weight: Themes.font_bold
            }

            CustomButton {
                text: "Pro Account"
                font.pointSize: Themes.text_xs
                leftPadding: Themes.p_2
                rightPadding: Themes.p_2
                topPadding: Themes.p_1
                bottomPadding: Themes.p_1

                icon {
                    source: "qrc:assets/icons/rocket.svg"
                    color: Themes.blue
                    width: Themes.w_2
                    height: Themes.h_2
                }

                background: Rectangle {
                    color: "transparent"
                    border.color: Themes.blue
                    border.width: 0.5
                    radius: Themes.rounded_sm
                }

            }

        }

    }

    // FOLDER STRUCTURE
    Column {
        // ONE CALENDAR

        property var calendars: AppState.getSidebarCalendars()

        width: parent.width
        spacing: Themes.m_1

        // HEADER AND TOOLS
        MainHeader {
            id: mainHeader
        }

        SidebarCalendar {
            calendarData: parent.calendars[0]
            calendarId: parent.calendars[0].id
            name: parent.calendars[0].title
        }

        CustomText {
            text: "Groups / Collaborations"
            font.pointSize: Themes.text_sm
            font.bold: true
        }

        Column {
            width: parent.width
            spacing: Themes.m_1 / 2

            Rectangle {
                width: parent.width
                height: calendar2.height
                color: Qt.rgba(Themes.teal.r, Themes.teal.g, Themes.teal.b, 0.3)
                radius: Themes.rounded_xs

                CustomButton {
                    id: calendar2

                    leftPadding: Themes.p_2
                    rightPadding: Themes.p_2
                    topPadding: Themes.p_1
                    bottomPadding: Themes.p_1
                    background: null
                    text: "CS3307 - Group"
                    palette.buttonText: Themes.teal
                    font.pointSize: Themes.text_sm

                    icon {
                        color: Themes.teal
                        source: "qrc:assets/icons/calendar"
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
                    height: categories2.implicitHeight
                    width: 1
                    color: Themes.teal
                }

                Column {
                    id: categories2

                    width: parent.width

                    RowLayout {
                        width: parent.width

                        CustomText {
                            padding: Themes.p_1
                            text: "Jeffrey"
                            font.pointSize: Themes.text_sm
                        }

                        // SPACER
                        Item {
                            Layout.fillWidth: true // This pushes the rectangle to the right
                        }

                        Rectangle {
                            // Remove Layout.alignment
                            Layout.preferredWidth: Themes.w_2
                            Layout.preferredHeight: Themes.w_2
                            radius: Themes.rounded_full
                            color: Themes.red
                        }

                    }

                    RowLayout {
                        width: parent.width

                        CustomText {
                            padding: Themes.p_1
                            text: "Saifi"
                            font.pointSize: Themes.text_sm
                        }

                        // SPACER
                        Item {
                            Layout.fillWidth: true // This pushes the rectangle to the right
                        }

                        Rectangle {
                            // Remove Layout.alignment
                            Layout.preferredWidth: Themes.w_2
                            Layout.preferredHeight: Themes.w_2
                            radius: Themes.rounded_full
                            color: Themes.peach
                        }

                    }

                    RowLayout {
                        width: parent.width

                        CustomText {
                            padding: Themes.p_1
                            text: "ChatGpt"
                            font.pointSize: Themes.text_sm
                            font.strikeout: true
                            opacity: 0.3
                        }

                        // SPACER
                        Item {
                            Layout.fillWidth: true // This pushes the rectangle to the right
                        }

                        Rectangle {
                            // Remove Layout.alignment
                            Layout.preferredWidth: Themes.w_2
                            Layout.preferredHeight: Themes.w_2
                            radius: Themes.rounded_full
                            color: Themes.rosewater
                        }

                    }

                    RowLayout {
                        width: parent.width

                        CustomText {
                            padding: Themes.p_1
                            text: "Claude"
                            font.pointSize: Themes.text_sm
                            font.strikeout: true
                            opacity: 0.3
                        }

                        // SPACER
                        Item {
                            Layout.fillWidth: true // This pushes the rectangle to the right
                        }

                        Rectangle {
                            // Remove Layout.alignment
                            Layout.preferredWidth: Themes.w_2
                            Layout.preferredHeight: Themes.w_2
                            radius: Themes.rounded_full
                            color: Themes.maroon
                        }

                    }

                    RowLayout {
                        width: parent.width

                        CustomText {
                            // font.strikeout: true
                            // opacity: 0.3

                            padding: Themes.p_1
                            text: "Tasks"
                            font.pointSize: Themes.text_sm
                        }

                        // SPACER
                        Item {
                            Layout.fillWidth: true // This pushes the rectangle to the right
                        }

                        Rectangle {
                            // Remove Layout.alignment
                            Layout.preferredWidth: Themes.w_2
                            Layout.preferredHeight: Themes.w_2
                            radius: Themes.rounded_full
                            color: Themes.lavender
                        }

                    }

                }

            }

        }

    }

}
