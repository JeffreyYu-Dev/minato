import Minato 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

Item {
    id: profilePage

    property var user: AppState.getUser()
    property var availableThemes: ["Latte", "Frappe", "Macchiato", "Mocha"]
    property var recoveryCodes: ["ABC123", "DEF456", "GHI789", "JKL012", "MNO345", "PQR678", "STU901", "VWX234"]

    anchors.fill: parent

    Auth {
        id: auth
    }

    ColumnLayout {
        spacing: Themes.m_6

        anchors {
            fill: parent
            margins: Themes.m_6
        }

        // Header with back button
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: Themes.h_12

            CustomButton {
                text: "‹"
                Layout.preferredWidth: Themes.w_12
                Layout.preferredHeight: Themes.h_12
                onClicked: windowManager.pop()

                background: Rectangle {
                    color: parent.hovered ? Themes.surface1 : Themes.surface0
                    radius: Themes.rounded_sm
                }

            }

            CustomText {
                text: "Profile"
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignLeft

                font {
                    pointSize: Themes.text_2xl
                    bold: true
                }

            }

        }

        // Profile content
        ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true

            ColumnLayout {
                width: parent.width
                spacing: Themes.m_6

                // Profile picture section
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Themes.m_4
                    Layout.alignment: Qt.AlignHCenter

                    Avatar {
                        id: profileAvatar

                        Layout.preferredWidth: Themes.w_24
                        Layout.preferredHeight: Themes.h_24
                        Layout.alignment: Qt.AlignHCenter
                    }

                    CustomButton {
                        text: "Change Photo"
                        Layout.alignment: Qt.AlignHCenter
                        font.pointSize: Themes.text_sm

                        background: Rectangle {
                            color: parent.hovered ? Themes.surface1 : Themes.surface0
                            radius: Themes.rounded_sm
                        }

                    }

                }

                // Personal Information Section
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Themes.m_4

                    CustomText {
                        text: "Personal Information"
                        Layout.fillWidth: true

                        font {
                            pointSize: Themes.text_lg
                            bold: true
                        }

                    }

                    // Username field
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: Themes.m_1

                        CustomText {
                            text: "Username"
                            color: Themes.subtext0

                            font {
                                pointSize: Themes.text_sm
                            }

                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Themes.m_2

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: Themes.h_10
                                color: Themes.surface0
                                radius: Themes.rounded_sm
                                border.color: Themes.surface1
                                border.width: 1

                                CustomText {
                                    text: user.username || "N/A"
                                    font.pointSize: Themes.text_base

                                    anchors {
                                        left: parent.left
                                        right: parent.right
                                        verticalCenter: parent.verticalCenter
                                        margins: Themes.m_2
                                    }

                                }

                            }

                            CustomButton {
                                text: "Change"
                                Layout.preferredWidth: Themes.w_20
                                Layout.preferredHeight: Themes.h_10
                                font.pointSize: Themes.text_sm
                                onClicked: changeUsernameDialog.open()

                                background: Rectangle {
                                    color: parent.hovered ? Themes.surface1 : Themes.surface0
                                    radius: Themes.rounded_sm
                                }

                            }

                        }

                    }

                    // First Name field
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: Themes.m_1

                        CustomText {
                            text: "First Name"
                            color: Themes.subtext0

                            font {
                                pointSize: Themes.text_sm
                            }

                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: Themes.h_10
                            color: Themes.surface0
                            radius: Themes.rounded_sm
                            border.color: Themes.surface1
                            border.width: 1

                            CustomText {
                                text: user.firstName || user.firstname || "N/A"
                                font.pointSize: Themes.text_base

                                anchors {
                                    left: parent.left
                                    right: parent.right
                                    verticalCenter: parent.verticalCenter
                                    margins: Themes.m_2
                                }

                            }

                        }

                    }

                    // Last Name field
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: Themes.m_1

                        CustomText {
                            text: "Last Name"
                            color: Themes.subtext0

                            font {
                                pointSize: Themes.text_sm
                            }

                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: Themes.h_10
                            color: Themes.surface0
                            radius: Themes.rounded_sm
                            border.color: Themes.surface1
                            border.width: 1

                            CustomText {
                                text: user.lastName || user.lastname || "N/A"
                                font.pointSize: Themes.text_base

                                anchors {
                                    left: parent.left
                                    right: parent.right
                                    verticalCenter: parent.verticalCenter
                                    margins: Themes.m_2
                                }

                            }

                        }

                    }

                    // Edit Profile Details button
                    CustomButton {
                        text: "Edit Profile Details"
                        Layout.fillWidth: true
                        font.pointSize: Themes.text_base
                        onClicked: editProfileDialog.open()

                        background: Rectangle {
                            color: parent.hovered ? Themes.surface1 : Themes.surface0
                            radius: Themes.rounded_sm
                        }

                    }

                }

                // Security Section
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Themes.m_4

                    CustomText {
                        text: "Security"
                        Layout.fillWidth: true

                        font {
                            pointSize: Themes.text_lg
                            bold: true
                        }

                    }

                    CustomButton {
                        text: "Change Password"
                        Layout.fillWidth: true
                        font.pointSize: Themes.text_base
                        onClicked: changePasswordDialog.open()

                        background: Rectangle {
                            color: parent.hovered ? Themes.surface1 : Themes.surface0
                            radius: Themes.rounded_sm
                        }

                    }

                    CustomButton {
                        text: "View Recovery Codes"
                        Layout.fillWidth: true
                        font.pointSize: Themes.text_base
                        onClicked: recoveryCodesDialog.open()

                        background: Rectangle {
                            color: parent.hovered ? Themes.surface1 : Themes.surface0
                            radius: Themes.rounded_sm
                        }

                    }

                }

                // Appearance Section
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Themes.m_4

                    CustomText {
                        text: "Appearance"
                        Layout.fillWidth: true

                        font {
                            pointSize: Themes.text_lg
                            bold: true
                        }

                    }

                    CustomText {
                        text: "Theme"
                        color: Themes.subtext0
                        Layout.fillWidth: true

                        font {
                            pointSize: Themes.text_sm
                        }

                    }

                    // Theme selection grid
                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        rowSpacing: Themes.m_2
                        columnSpacing: Themes.m_2

                        Repeater {
                            model: availableThemes

                            CustomButton {
                                Layout.fillWidth: true
                                Layout.preferredHeight: Themes.h_12
                                text: modelData
                                font.pointSize: Themes.text_base
                                palette.buttonText: Themes.currentTheme === modelData ? Themes.base : Themes.text
                                onClicked: {
                                    Themes.currentTheme = modelData;
                                }

                                background: Rectangle {
                                    color: Themes.currentTheme === modelData ? Themes.lavender : (parent.hovered ? Themes.surface1 : Themes.surface0)
                                    radius: Themes.rounded_sm
                                    border.color: Themes.currentTheme === modelData ? Themes.lavender : Themes.surface1
                                    border.width: Themes.currentTheme === modelData ? 2 : 1
                                }

                            }

                        }

                    }

                }

                // Account type section
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Themes.m_4

                    CustomText {
                        text: "Account Type"
                        Layout.fillWidth: true

                        font {
                            pointSize: Themes.text_lg
                            bold: true
                        }

                    }

                    CustomButton {
                        text: "Pro Account"
                        Layout.fillWidth: true
                        font.pointSize: Themes.text_base

                        icon {
                            source: "qrc:assets/icons/rocket.svg"
                            color: Themes.blue
                            width: Themes.w_4
                            height: Themes.h_4
                        }

                        background: Rectangle {
                            color: "transparent"
                            border.color: Themes.blue
                            border.width: 1
                            radius: Themes.rounded_sm
                        }

                    }

                }

                // Actions section
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Themes.m_4

                    CustomText {
                        text: "Actions"
                        Layout.fillWidth: true

                        font {
                            pointSize: Themes.text_lg
                            bold: true
                        }

                    }

                    CustomButton {
                        text: "Logout"
                        Layout.fillWidth: true
                        font.pointSize: Themes.text_base
                        palette.buttonText: Themes.base
                        onClicked: {
                            auth.logout();
                        }

                        background: Rectangle {
                            color: parent.hovered ? Themes.red : Themes.surface0
                            radius: Themes.rounded_sm
                        }

                    }

                }

            }

        }

    }

    // Change Username Dialog
    Modal {
        id: changeUsernameDialog

        width: 400

        ColumnLayout {
            width: parent.width
            spacing: Themes.m_4

            CustomText {
                text: "Change Username"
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
                    text: "New Username"
                    color: Themes.subtext0

                    font {
                        pointSize: Themes.text_sm
                    }

                }

                TextField {
                    id: newUsernameField

                    width: parent.width
                    placeholderText: "Enter new username"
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
                    onClicked: changeUsernameDialog.close()

                    background: Rectangle {
                        color: parent.hovered ? Themes.surface1 : Themes.surface0
                        radius: Themes.rounded_sm
                    }

                }

                CustomButton {
                    text: "Save"
                    Layout.fillWidth: true
                    onClicked: {
                        // TODO: Implement username change
                        console.log("Change username to:", newUsernameField.text);
                        changeUsernameDialog.close();
                    }

                    background: Rectangle {
                        color: parent.hovered ? Themes.lavender : Themes.surface0
                        radius: Themes.rounded_sm
                    }

                }

            }

        }

    }

    // Change Password Dialog
    Modal {
        id: changePasswordDialog

        width: 400

        ColumnLayout {
            width: parent.width
            spacing: Themes.m_4

            CustomText {
                text: "Change Password"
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
                    text: "Current Password"
                    color: Themes.subtext0

                    font {
                        pointSize: Themes.text_sm
                    }

                }

                TextField {
                    id: currentPasswordField

                    width: parent.width
                    placeholderText: "Enter current password"
                    font.family: Themes.defaultFont
                    font.pointSize: Themes.text_base
                    color: Themes.text
                    padding: Themes.p_2
                    echoMode: TextInput.Password

                    background: Rectangle {
                        radius: Themes.rounded_sm
                        border.color: Themes.surface0
                        color: Themes.base
                    }

                }

            }

            Column {
                Layout.fillWidth: true
                spacing: Themes.m_1

                CustomText {
                    text: "New Password"
                    color: Themes.subtext0

                    font {
                        pointSize: Themes.text_sm
                    }

                }

                TextField {
                    id: newPasswordField

                    width: parent.width
                    placeholderText: "Enter new password"
                    font.family: Themes.defaultFont
                    font.pointSize: Themes.text_base
                    color: Themes.text
                    padding: Themes.p_2
                    echoMode: TextInput.Password

                    background: Rectangle {
                        radius: Themes.rounded_sm
                        border.color: Themes.surface0
                        color: Themes.base
                    }

                }

            }

            Column {
                Layout.fillWidth: true
                spacing: Themes.m_1

                CustomText {
                    text: "Confirm New Password"
                    color: Themes.subtext0

                    font {
                        pointSize: Themes.text_sm
                    }

                }

                TextField {
                    id: confirmPasswordField

                    width: parent.width
                    placeholderText: "Confirm new password"
                    font.family: Themes.defaultFont
                    font.pointSize: Themes.text_base
                    color: Themes.text
                    padding: Themes.p_2
                    echoMode: TextInput.Password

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
                    onClicked: changePasswordDialog.close()

                    background: Rectangle {
                        color: parent.hovered ? Themes.surface1 : Themes.surface0
                        radius: Themes.rounded_sm
                    }

                }

                CustomButton {
                    text: "Change Password"
                    Layout.fillWidth: true
                    onClicked: {
                        // TODO: Implement password change
                        console.log("Change password");
                        changePasswordDialog.close();
                    }

                    background: Rectangle {
                        color: parent.hovered ? Themes.lavender : Themes.surface0
                        radius: Themes.rounded_sm
                    }

                }

            }

        }

    }

    // Edit Profile Dialog
    Modal {
        id: editProfileDialog

        width: 400

        ColumnLayout {
            width: parent.width
            spacing: Themes.m_4

            CustomText {
                text: "Edit Profile"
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
                    text: "First Name"
                    color: Themes.subtext0

                    font {
                        pointSize: Themes.text_sm
                    }

                }

                TextField {
                    id: firstNameField

                    width: parent.width
                    placeholderText: "Enter first name"
                    font.family: Themes.defaultFont
                    font.pointSize: Themes.text_base
                    color: Themes.text
                    padding: Themes.p_2
                    text: user.firstName || user.firstname || ""

                    background: Rectangle {
                        radius: Themes.rounded_sm
                        border.color: Themes.surface0
                        color: Themes.base
                    }

                }

            }

            Column {
                Layout.fillWidth: true
                spacing: Themes.m_1

                CustomText {
                    text: "Last Name"
                    color: Themes.subtext0

                    font {
                        pointSize: Themes.text_sm
                    }

                }

                TextField {
                    id: lastNameField

                    width: parent.width
                    placeholderText: "Enter last name"
                    font.family: Themes.defaultFont
                    font.pointSize: Themes.text_base
                    color: Themes.text
                    padding: Themes.p_2
                    text: user.lastName || user.lastname || ""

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
                    onClicked: editProfileDialog.close()

                    background: Rectangle {
                        color: parent.hovered ? Themes.surface1 : Themes.surface0
                        radius: Themes.rounded_sm
                    }

                }

                CustomButton {
                    text: "Save"
                    Layout.fillWidth: true
                    onClicked: {
                        // TODO: Implement profile update
                        console.log("Update profile:", firstNameField.text, lastNameField.text);
                        editProfileDialog.close();
                    }

                    background: Rectangle {
                        color: parent.hovered ? Themes.lavender : Themes.surface0
                        radius: Themes.rounded_sm
                    }

                }

            }

        }

    }

    // Recovery Codes Dialog
    Modal {
        id: recoveryCodesDialog

        width: 500

        ColumnLayout {
            width: parent.width
            spacing: Themes.m_4

            CustomText {
                text: "Recovery Codes"
                Layout.fillWidth: true

                font {
                    pointSize: Themes.text_xl
                    bold: true
                }

            }

            CustomText {
                text: "Save these codes in a safe place. You can use them to recover your account if you lose access."
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                color: Themes.subtext0

                font {
                    pointSize: Themes.text_sm
                }

            }

            // Recovery codes grid
            GridLayout {
                Layout.fillWidth: true
                columns: 2
                rowSpacing: Themes.m_2
                columnSpacing: Themes.m_2

                Repeater {
                    model: recoveryCodes

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: Themes.h_8
                        color: Themes.surface0
                        radius: Themes.rounded_sm
                        border.color: Themes.surface1
                        border.width: 1

                        CustomText {
                            text: modelData
                            anchors.centerIn: parent
                            font.pointSize: Themes.text_base
                            font.family: "monospace"
                        }

                    }

                }

            }

            CustomButton {
                text: "Close"
                Layout.fillWidth: true
                onClicked: recoveryCodesDialog.close()

                background: Rectangle {
                    color: parent.hovered ? Themes.surface1 : Themes.surface0
                    radius: Themes.rounded_sm
                }

            }

        }

    }

}
