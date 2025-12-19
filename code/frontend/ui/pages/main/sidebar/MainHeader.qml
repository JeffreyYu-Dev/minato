import Minato 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

RowLayout {
    function colorToHex(color) {
        var red = Math.round(color.r * 255).toString(16).padStart(2, '0');
        var green = Math.round(color.g * 255).toString(16).padStart(2, '0');
        var blue = Math.round(color.b * 255).toString(16).padStart(2, '0');
        return "#" + red + green + blue;
    }

    width: parent.width // Change from Layout.fillWidth

    CalendarController {
        id: calendarController
    }

    CustomText {
        text: "Calendars"
        font.pointSize: Themes.text_base
        font.bold: true
    }

    Item {
        Layout.fillWidth: true // Spacer
    }

    Row {
        spacing: Themes.m_1

        CustomButton {
            onClicked: {
                joinGroupDialog.open();
            }
            background: null

            icon {
                source: "qrc:assets/icons/plus.svg"
                color: Themes.text
            }

        }

        CustomButton {
            onClicked: {
                createGroupDialog.open();
            }
            background: null

            icon {
                source: "qrc:assets/icons/square-pen.svg"
                color: Themes.text
            }

        }

    }

    // Create Group Dialog
    Modal {
        id: createGroupDialog

        property color selectedColour: Themes.lavender

        width: 400

        ColumnLayout {
            width: parent.width
            spacing: Themes.m_4

            CustomText {
                text: "Create New Group"
                Layout.fillWidth: true

                font {
                    pointSize: Themes.text_xl
                    bold: true
                }

            }

            Column {
                Layout.fillWidth: true
                spacing: Themes.m_1

                CustomText {
                    text: "Group Name"
                    color: Themes.subtext0

                    font {
                        pointSize: Themes.text_sm
                    }

                }

                TextField {
                    id: groupNameField

                    width: parent.width
                    placeholderText: "Enter group name"
                    font.family: Themes.defaultFont
                    font.pointSize: Themes.text_base
                    color: Themes.text
                    padding: Themes.p_2

                    background: Rectangle {
                        radius: Themes.rounded_sm
                        border.color: Themes.surface0
                        color: Themes.base
                    }

                }

            }

            Column {
                Layout.fillWidth: true
                spacing: Themes.m_2

                CustomText {
                    text: "Colour"
                    color: Themes.subtext0

                    font {
                        pointSize: Themes.text_sm
                    }

                }

                Row {
                    spacing: Themes.m_2

                    Repeater {
                        model: Themes.getColourPalette()

                        Rectangle {
                            width: Themes.w_4
                            height: Themes.h_4
                            radius: Themes.rounded_full
                            color: createGroupDialog.selectedColour === modelData ? modelData : Qt.rgba(modelData.r, modelData.g, modelData.b, 0.2)

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    createGroupDialog.selectedColour = modelData;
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
                    text: "Cancel"
                    Layout.fillWidth: true
                    onClicked: createGroupDialog.close()

                    background: Rectangle {
                        color: parent.hovered ? Themes.surface1 : Themes.surface0
                        radius: Themes.rounded_sm
                    }

                }

                CustomButton {
                    text: "Create"
                    Layout.fillWidth: true
                    enabled: groupNameField.text.trim() !== "" && createGroupDialog.selectedColour
                    onClicked: {
                        if (groupNameField.text.trim() === "") {
                            console.error("Group name cannot be empty");
                            return ;
                        }
                        var colorHex = colorToHex(createGroupDialog.selectedColour);
                        console.log("Creating group:", groupNameField.text.trim(), "with colour:", colorHex);
                        calendarController.createCalendar(groupNameField.text.trim(), colorHex);
                    }

                    background: Rectangle {
                        color: parent.hovered ? Themes.lavender : Themes.surface0
                        radius: Themes.rounded_sm
                    }

                }

            }

        }

    }

    // Join Group Dialog
    Modal {
        id: joinGroupDialog

        width: 400

        ColumnLayout {
            width: parent.width
            spacing: Themes.m_4

            CustomText {
                text: "Join Group"
                Layout.fillWidth: true

                font {
                    pointSize: Themes.text_xl
                    bold: true
                }

            }

            CustomText {
                text: "Enter the group code to join"
                Layout.fillWidth: true
                color: Themes.subtext0

                font {
                    pointSize: Themes.text_sm
                }

            }

            Column {
                Layout.fillWidth: true
                spacing: Themes.m_1

                CustomText {
                    text: "Group Code"
                    color: Themes.subtext0

                    font {
                        pointSize: Themes.text_sm
                    }

                }

                TextField {
                    id: groupCodeInput

                    width: parent.width
                    placeholderText: "Enter group code (e.g., GRP-XXXX-XXXX)"
                    font.family: Themes.defaultFont
                    font.pointSize: Themes.text_base
                    color: Themes.text
                    padding: Themes.p_2

                    background: Rectangle {
                        radius: Themes.rounded_sm
                        border.color: Themes.surface0
                        color: Themes.base
                    }

                }

            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Themes.m_2

                CustomButton {
                    text: "Cancel"
                    Layout.fillWidth: true
                    onClicked: {
                        groupCodeInput.text = "";
                        joinGroupDialog.close();
                    }

                    background: Rectangle {
                        color: parent.hovered ? Themes.surface1 : Themes.surface0
                        radius: Themes.rounded_sm
                    }

                }

                CustomButton {
                    text: "Join"
                    Layout.fillWidth: true
                    enabled: groupCodeInput.text.trim() !== ""
                    onClicked: {
                        var groupCode = groupCodeInput.text.trim();
                        if (groupCode === "") {
                            console.error("Group code cannot be empty");
                            return ;
                        }
                        console.log("Joining group with code:", groupCode);
                        calendarController.joinGroup(groupCode);
                    }

                    background: Rectangle {
                        color: parent.hovered ? Themes.lavender : Themes.surface0
                        radius: Themes.rounded_sm
                    }

                }

            }

        }

    }

    Connections {
        // TODO: Refresh sidebar calendars by fetching them from the API
        // For now, the user may need to refresh the page or the calendars will update on next login

        function onCreateCalendarSuccess(success) {
            if (success) {
                console.log("Group created successfully");
                groupNameField.text = "";
                createGroupDialog.selectedColour = Themes.lavender;
                createGroupDialog.close();
            } else {
                console.error("Failed to create group");
            }
        }

        function onJoinGroupSuccess(success) {
            if (success) {
                console.log("Successfully joined group");
                groupCodeInput.text = "";
                joinGroupDialog.close();
            } else {
                console.error("Failed to join group - invalid code or already a member");
            }
        }

        target: calendarController
    }

}
