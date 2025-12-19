import Minato 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

// TOOLS
Rectangle {
    // Show the month and year for week view

    id: tools

    property var displayedDate: new Date()
    property string currentView: "week"
    property bool rightSidebarOpen: false

    signal previousDate()
    signal nextDate()
    signal toggleRightSidebar()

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

        if (currentView === "day")
            return getDayName(displayedDate.getDay()) + ", " + getMonthName(displayedDate.getMonth()) + " " + displayedDate.getDate() + ", " + displayedDate.getFullYear();
        else if (currentView === "week")
            return getMonthName(displayedDate.getMonth()) + " " + displayedDate.getFullYear();
        else if (currentView === "month")
            return getMonthName(displayedDate.getMonth()) + " " + displayedDate.getFullYear();
        else if (currentView === "year")
            return displayedDate.getFullYear().toString();
        return getMonthName(displayedDate.getMonth()) + " " + displayedDate.getFullYear();
    }

    radius: Themes.rounded_sm
    Layout.alignment: Qt.AlignTop
    Layout.fillWidth: true
    Layout.preferredHeight: Themes.h_12
    color: Themes.base

    CalendarController {
        id: calendarController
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

        // Refresh Button
        CustomButton {
            id: refreshButton

            Layout.fillHeight: true
            Layout.preferredWidth: height
            text: "↻"
            font.bold: true
            onClicked: {
                calendarController.refreshCalendars();
            }
        }

        // Right Sidebar Toggle Button
        CustomButton {
            id: rightSidebarButton

            Layout.fillHeight: true
            Layout.preferredWidth: height
            onClicked: {
                tools.toggleRightSidebar();
            }

            icon {
                source: tools.rightSidebarOpen ? "qrc:assets/icons/panel-right-close.svg" : "qrc:assets/icons/panel-right-open.svg"
                color: Themes.text
            }

        }

        // Group Settings Button (only show for group calendars)
        CustomButton {
            // First calendar (index 0) is personal, others are groups

            id: groupSettingsButton

            property bool isGroupCalendar: {
                var selected = AppState.selectedCalendar;
                if (!selected)
                    return false;

                var calendars = AppState.sidebarCalendars || [];
                if (calendars.length <= 1)
                    return false;

                // No groups if only one calendar
                // Check if selected calendar is NOT the first calendar (first is personal, rest are groups)
                for (var i = 0; i < calendars.length; i++) {
                    var cal = calendars[i];
                    if (!cal)
                        continue;

                    var calId = cal.id || cal.title || "";
                    if (calId === selected || cal.title === selected)
                        return i > 0;

                }
                return false;
            }
            property var selectedCalendarData: {
                if (!isGroupCalendar)
                    return null;

                var selected = AppState.selectedCalendar;
                var calendars = AppState.sidebarCalendars || [];
                for (var i = 0; i < calendars.length; i++) {
                    var cal = calendars[i];
                    if (!cal)
                        continue;

                    var calId = cal.id || cal.title || "";
                    if (calId === selected || cal.title === selected)
                        return cal;

                }
                return null;
            }
            // Check if current user is the owner of the group
            property bool isCurrentUserOwner: {
                if (!selectedCalendarData || !selectedCalendarData.group || !selectedCalendarData.group.members)
                    return false;

                var currentUser = AppState.user || {
                };
                var currentUserId = currentUser.id || currentUser.userId || currentUser.username || "";
                var members = selectedCalendarData.group.members || [];
                for (var i = 0; i < members.length; i++) {
                    var member = members[i];
                    if (!member)
                        continue;

                    var memberUserId = member.userId || member.id || (member.user && (member.user.id || member.user.userId || member.user.username)) || "";
                    if ((memberUserId === currentUserId || memberUserId === currentUser.username) && member.isOwner === true)
                        return true;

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

        // Close dialog if selected calendar changes to a non-group calendar
        Connections {
            function onSelectedCalendarChanged() {
                if (!groupSettingsButton.isGroupCalendar && groupSettingsDialog.opened)
                    groupSettingsDialog.close();

            }

            target: AppState
        }

        ColumnLayout {
            width: parent.width
            spacing: Themes.m_4

            CustomText {
                text: "Group Settings" + (groupSettingsButton.selectedCalendarData && groupSettingsButton.selectedCalendarData.title ? ": " + groupSettingsButton.selectedCalendarData.title : "")
                Layout.fillWidth: true

                font {
                    pointSize: Themes.text_xl
                    bold: true
                }

            }

            // Group Code Section
            Column {
                Layout.fillWidth: true
                spacing: Themes.m_2

                CustomText {
                    text: "Group Code"
                    color: Themes.subtext0

                    font {
                        pointSize: Themes.text_sm
                    }

                }

                RowLayout {
                    width: parent.width
                    spacing: Themes.m_2

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: Themes.h_10
                        color: Themes.surface0
                        radius: Themes.rounded_sm
                        border.color: Themes.surface1
                        border.width: 1

                        CustomText {
                            id: groupCodeText

                            text: groupSettingsButton.selectedCalendarData.group.code
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.leftMargin: Themes.p_2
                            font.pointSize: Themes.text_base
                            font.family: "monospace"
                            color: Themes.text
                        }

                    }

                    CustomButton {
                        id: copyButton

                        property string buttonText: "Copy"

                        Layout.preferredWidth: Themes.w_12
                        Layout.preferredHeight: Themes.h_10
                        text: copyButton.buttonText
                        onClicked: {
                            var codeToCopy = groupCodeText.text;
                            // Copy to clipboard (works on Arch Linux with X11/Wayland)
                            try {
                                // Qt.application.clipboard works on all platforms including Linux
                                if (Qt.application && Qt.application.clipboard) {
                                    Qt.application.clipboard.text = codeToCopy;
                                    console.log("Group code copied to clipboard:", codeToCopy);
                                } else {
                                    console.warn("Clipboard not available. Group code:", codeToCopy);
                                }
                            } catch (e) {
                                console.error("Error copying to clipboard:", e);
                                console.log("Group code (manual copy):", codeToCopy);
                            }
                            // Update button text to show success
                            copyButton.buttonText = "Copied!";
                            copyButtonTimer.restart();
                        }

                        Timer {
                            id: copyButtonTimer

                            interval: 2000
                            onTriggered: {
                                copyButton.buttonText = "Copy";
                            }
                        }

                        background: Rectangle {
                            color: parent.hovered ? Themes.surface1 : Themes.surface0
                            radius: Themes.rounded_sm
                        }

                    }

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

                    CustomText {
                        visible: groupSettingsButton.selectedCalendarData.group.members.length === 0
                        width: parent.width
                        text: "No members found in this group"
                        color: Themes.subtext0
                        font.pointSize: Themes.text_sm
                        horizontalAlignment: Text.AlignHCenter
                        padding: Themes.p_4
                    }

                    Repeater {
                        id: membersRepeater

                        model: groupSettingsButton.selectedCalendarData.group.members

                        RowLayout {
                            id: memberRow

                            width: parent.width
                            spacing: Themes.m_2

                            CustomText {
                                text: {
                                    // Use user object from the API format
                                    if (modelData.user) {
                                        var firstName = modelData.user.firstName || "";
                                        var lastName = modelData.user.lastName || "";
                                        var fullName = (firstName + " " + lastName).trim();
                                        if (fullName)
                                            return fullName;

                                        return modelData.user.username || "Unknown User";
                                    }
                                    // Fallback to direct properties
                                    return modelData.name || modelData.username || "Unknown User";
                                }
                                Layout.fillWidth: true

                                font {
                                    pointSize: Themes.text_base
                                }

                            }

                            // Show permission text when:
                            // 1. Current user is NOT an owner (members view) - show actual permission, OR
                            // 2. Current user IS an owner AND viewing themselves (owner viewing owner) - show "owner"
                            CustomText {
                                text: {
                                    if (modelData.isOwner)
                                        return "owner";

                                    // For members, show their actual permission
                                    var perm = (modelData.permission || "read").toLowerCase();
                                    return perm;
                                }
                                visible: !groupSettingsButton.isCurrentUserOwner || modelData.isOwner
                                color: modelData.isOwner ? Themes.lavender : Themes.subtext0
                                font.pointSize: Themes.text_sm
                                horizontalAlignment: Text.AlignHCenter
                                Layout.preferredWidth: 150
                            }

                            // Show combo box for owners to change permissions (only for non-owner members)
                            ComboBox {
                                id: permissionCombo

                                property string currentPermission: modelData.permission || "read"
                                property string memberId: modelData.userId || modelData.id || ""

                                visible: groupSettingsButton.isCurrentUserOwner && !modelData.isOwner
                                enabled: groupSettingsButton.isCurrentUserOwner && !modelData.isOwner
                                Layout.preferredWidth: 150
                                model: ["read", "full-access"]
                                font.family: Themes.defaultFont
                                font.pointSize: Themes.text_base
                                currentIndex: {
                                    var perm = currentPermission.toLowerCase();
                                    if (perm === "read")
                                        return 0;

                                    if (perm === "full-access")
                                        return 1;

                                    return 0;
                                }
                                onActivated: function(index) {
                                    if (!groupSettingsButton.isCurrentUserOwner || modelData.isOwner)
                                        return ;

                                    var newPermission = model[index];
                                    var calendarData = groupSettingsButton.selectedCalendarData;
                                    if (!calendarData) {
                                        console.log("No calendar data available");
                                        return ;
                                    }
                                    var calendarId = calendarData.id || calendarData.title || "";
                                    if (!calendarId) {
                                        console.log("No calendar ID found");
                                        return ;
                                    }
                                    // Get memberId from modelData, checking both direct properties and nested user object
                                    var memberId = modelData.userId || modelData.id || "";
                                    if (!memberId && modelData.user)
                                        memberId = modelData.user.id || modelData.user.userId || "";

                                    if (!memberId) {
                                        console.log("No member ID found");
                                        return ;
                                    }
                                    console.log("Updating permission for member", memberId, "to", newPermission, "in calendar", calendarId);
                                    calendarController.updateGroupMemberPermission(calendarId, memberId, newPermission);
                                }

                                Connections {
                                    function onUpdateMemberPermissionSuccess(success) {
                                        if (success)
                                            console.log("Permission updated successfully");
                                        else
                                            console.log("Failed to update permission");
                                    }

                                    target: calendarController
                                }

                                background: Rectangle {
                                    radius: Themes.rounded_sm
                                    border.color: Themes.surface0
                                    color: Themes.surface0
                                }

                                contentItem: Text {
                                    text: permissionCombo.displayText
                                    font: permissionCombo.font
                                    color: Themes.lavender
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

            RowLayout {
                Layout.fillWidth: true
                spacing: Themes.m_2

                CustomButton {
                    text: "Leave Group"
                    Layout.preferredWidth: 120
                    onClicked: {
                        var calendarData = groupSettingsButton.selectedCalendarData;
                        if (!calendarData) {
                            console.log("No calendar data available");
                            return ;
                        }
                        var calendarId = calendarData.id || calendarData.title || "";
                        if (!calendarId) {
                            console.log("No calendar ID found");
                            return ;
                        }
                        console.log("Leaving group with calendar ID:", calendarId);
                        calendarController.leaveGroup(calendarId);
                    }

                    background: Rectangle {
                        color: parent.hovered ? Themes.red : Qt.rgba(Themes.red.r, Themes.red.g, Themes.red.b, 0.8)
                        radius: Themes.rounded_sm
                    }

                }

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

            Connections {
                function onLeaveGroupSuccess(success) {
                    if (success) {
                        console.log("Successfully left group");
                        groupSettingsDialog.close();
                        // Automatically select the first calendar (personal calendar)
                        var calendars = AppState.sidebarCalendars || [];
                        if (calendars.length > 0) {
                            var firstCalendar = calendars[0];
                            var firstCalendarId = firstCalendar.id || firstCalendar.title || "";
                            if (firstCalendarId)
                                AppState.setSelectedCalendar(firstCalendarId);

                        }
                    } else {
                        console.log("Failed to leave group");
                    }
                }

                target: calendarController
            }

        }

    }

}
