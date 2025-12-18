import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import themes 1.0
import components 1.0

RowLayout {
    width: parent.width // Change from Layout.fillWidth

    CustomText {
        text: "Calendars"
        font.pointSize: Themes.text_base
        font.bold: true
    }

    Item {
        Layout.fillWidth: true // Spacer
    }

    Row {
        CustomButton {
            onClicked: {
                createGroupDialog.open();
            }
            background:null
            icon{
                source: "qrc:assets/icons/square-pen.svg"
                color: Themes.text
            }
        }

    }

    // Create Group Dialog
    Modal {
        id: createGroupDialog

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
                    onClicked: {
                        if (groupNameField.text.trim() === "") {
                            console.error("Group name cannot be empty");
                            return ;
                        }
                        // TODO: Implement API call to create group
                        console.log("Creating group:", groupNameField.text.trim());
                        // For now, just close the dialog
                        // When backend is ready, add:
                        // - HTTP POST request to /api/group with group name
                        // - Refresh sidebar calendars on success
                        groupNameField.text = "";
                        createGroupDialog.close();
                    }

                    background: Rectangle {
                        color: parent.hovered ? Themes.lavender : Themes.surface0
                        radius: Themes.rounded_sm
                    }

                }

            }

        }

    }

}
