import Minato 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

// TOOLS
Rectangle {
    id: tools
    radius: Themes.rounded_sm
    Layout.alignment: Qt.AlignTop
    Layout.fillWidth: true
    Layout.preferredHeight: Themes.h_12
    color: Themes.base

    property var displayedDate: new Date()
    property string currentView: "week"
    
    signal previousDate()
    signal nextDate()

    function getMonthName(month) {
        var months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];
        return months[month];
    }

    function getDayName(day) {
        var days = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"];
        return days[day];
    }

    function formatDateText() {
        if (!displayedDate)
            return "";
        
        if (currentView === "day") {
            return getDayName(displayedDate.getDay()) + ", " + getMonthName(displayedDate.getMonth()) + " " + displayedDate.getDate() + ", " + displayedDate.getFullYear();
        } else if (currentView === "week") {
            // Show the month and year for week view
            return getMonthName(displayedDate.getMonth()) + " " + displayedDate.getFullYear();
        } else if (currentView === "month") {
            return getMonthName(displayedDate.getMonth()) + " " + displayedDate.getFullYear();
        } else if (currentView === "year") {
            return displayedDate.getFullYear().toString();
        }
        return getMonthName(displayedDate.getMonth()) + " " + displayedDate.getFullYear();
    }

    RowLayout {
        width: parent.width - Themes.m_4
        height: parent.height - Themes.m_4
        anchors.centerIn: parent

        RowLayout {
            // prev/next day - month - year buttons
            Layout.fillHeight: true

            CustomButton {
                Layout.fillHeight: true
                Layout.preferredWidth: height
                text: "<"
                font.bold: true
                onClicked: {
                    tools.previousDate();
                }
            }

            CustomButton {
                Layout.fillHeight: true
                Layout.preferredWidth: height
                text: ">"
                font.bold: true
                onClicked: {
                    tools.nextDate();
                }
            }

            CustomText {
                text: tools.formatDateText()
            }

        }

        Item {
            Layout.fillWidth: true
        }

        // Group Settings Button (only show for group calendars)
        CustomButton {
            id: groupSettingsButton

            property bool isGroupCalendar: {
                var selected = AppState.selectedCalendar;
                if (!selected) return false;
                // Check if selected calendar is a group calendar
                // Group calendars typically have a different structure or identifier
                var calendars = AppState.sidebarCalendars || [];
                for (var i = 0; i < calendars.length; i++) {
                    var cal = calendars[i];
                    if (cal && (cal.id === selected || cal.title === selected)) {
                        // Check if it's a group calendar (has group property or is not "My Calendar")
                        return cal.title && cal.title !== "My Calendar" && cal.title.includes("Group");
                    }
                }
                return false;
            }

            visible: isGroupCalendar
            Layout.fillHeight: true
            Layout.preferredWidth: height
            background: null
            onClicked: {
                groupSettingsDialog.open();
            }
            icon {
                source: "qrc:assets/icons/settings.svg"
                color: Themes.text
            }
        }

    }

    // Group Settings Dialog
    Modal {
        id: groupSettingsDialog

        width: 500
        maxHeight: 600

        ColumnLayout {
            width: parent.width
            spacing: Themes.m_4

            CustomText {
                text: "Group Settings"
                Layout.fillWidth: true

                font {
                    pointSize: Themes.text_xl
                    bold: true
                }

            }

            CustomText {
                text: "Manage member permissions"
                Layout.fillWidth: true
                color: Themes.subtext0

                font {
                    pointSize: Themes.text_sm
                }

            }

            // Members List
            ScrollView {
                Layout.fillWidth: true
                Layout.preferredHeight: 300
                clip: true

                Column {
                    width: parent.width
                    spacing: Themes.m_2

                    // Sample members - TODO: Replace with actual group members from API
                    Repeater {
                        model: [
                            { name: "Jeffrey", permission: "read", userId: "1" },
                            { name: "Saifi", permission: "full-access", userId: "2" },
                            { name: "ChatGpt", permission: "read", userId: "3" },
                            { name: "Claude", permission: "read", userId: "4" }
                        ]

                        Rectangle {
                            width: parent.width
                            height: memberRow.implicitHeight + Themes.m_2
                            color: Themes.surface0
                            radius: Themes.rounded_sm

                            RowLayout {
                                id: memberRow

                                width: parent.width - Themes.m_4
                                anchors.centerIn: parent
                                spacing: Themes.m_2

                                CustomText {
                                    text: modelData.name
                                    Layout.fillWidth: true

                                    font {
                                        pointSize: Themes.text_base
                                    }

                                }

                                ComboBox {
                                    id: permissionCombo

                                    property string currentPermission: modelData.permission
                                    property string memberId: modelData.userId

                                    Layout.preferredWidth: 150
                                    model: ["read", "full-access"]
                                    currentIndex: currentPermission === "read" ? 0 : 1

                                    onActivated: function(index) {
                                        var newPermission = model[index];
                                        console.log("Changing permission for", modelData.name, "to", newPermission);
                                        // TODO: Implement API call to update member permission
                                        // HTTP PATCH request to /api/group/member with userId and new permission
                                    }

                                    background: Rectangle {
                                        radius: Themes.rounded_sm
                                        border.color: Themes.surface1
                                        color: Themes.base
                                    }

                                    contentItem: Text {
                                        text: permissionCombo.displayText
                                        font: permissionCombo.font
                                        color: Themes.text
                                        verticalAlignment: Text.AlignVCenter
                                        leftPadding: Themes.p_2
                                    }

                                    popup: Popup {
                                        y: permissionCombo.height - 1
                                        width: permissionCombo.width
                                        implicitHeight: contentItem.implicitHeight
                                        padding: 1

                                        contentItem: ListView {
                                            clip: true
                                            implicitHeight: contentHeight
                                            model: permissionCombo.popup.visible ? permissionCombo.delegateModel : null
                                            currentIndex: permissionCombo.highlightedIndex

                                            ScrollIndicator.vertical: ScrollIndicator {
                                            }

                                        }

                                        background: Rectangle {
                                            radius: Themes.rounded_sm
                                            border.color: Themes.surface0
                                            color: Themes.surface0
                                        }

                                    }

                                    delegate: ItemDelegate {
                                        width: permissionCombo.width
                                        text: modelData
                                        font: permissionCombo.font
                                        highlighted: permissionCombo.highlightedIndex === index

                                        background: Rectangle {
                                            color: parent.highlighted ? Themes.surface1 : "transparent"
                                        }

                                    }

                                }

                            }

                        }

                    }

                }

            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Themes.m_2

                Item {
                    Layout.fillWidth: true
                }

                CustomButton {
                    text: "Close"
                    Layout.preferredWidth: 100
                    onClicked: groupSettingsDialog.close()

                    background: Rectangle {
                        color: parent.hovered ? Themes.surface1 : Themes.surface0
                        radius: Themes.rounded_sm
                    }

                }

            }

        }

    }

}
