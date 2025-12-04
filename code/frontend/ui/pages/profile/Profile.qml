import Minato 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

Item {
    property var user: AppState.user
    property var availableThemes: ["Latte", "Frappe", "Macchiato", "Mocha"]
    property var recoveryCodes: ["ABC123", "DEF456", "GHI789", "JKL012", "MNO345", "PQR678", "STU901", "VWX234"]

    anchors.fill: parent

    Auth {
        id: auth

        onLogoutSuccess: function(success) {
            if (success) {
                console.log("Logout successful, navigating to login page");
                // Clear user data from AppState
                AppState.user = {
                };
                AppState.sidebarCalendars = [];
                // Navigate back to login page by popping all items
                // Pop until we reach the initialItem (login page at depth 1)
                if (typeof windowManager !== 'undefined' && windowManager.depth > 1) {
                    // Pop all items until we're back at the initial item (login)
                    while (windowManager.depth > 1)windowManager.pop()
                }
            }
        }
    }

    Profile {
        // TODO: Show error message to user
        // TODO: Show error message to user

        id: profile

        onNameChangeSuccess: function(success, message) {
            console.log("Name changed successfully:", message);
            editProfileDialog.close();
        }
        onNameChangeError: function(error) {
            console.error("Error changing name:", error);
        }
        onUsernameChangeSuccess: function(success, message) {
            console.log("Username changed successfully:", message);
            changeUsernameDialog.close();
        }
        onUsernameChangeError: function(error) {
            console.error("Error changing username:", error);
        }
        onPasswordChangeSuccess: function(success, message) {
            console.log("Password changed successfully:", message);
            // Clear password fields
            currentPasswordField.text = "";
            newPasswordField.text = "";
            confirmPasswordField.text = "";
            changePasswordDialog.close();
        }
        onPasswordChangeError: function(error) {
            console.error("Error changing password:", error);
        }
        onRecoveryCodesFetched: function(codes) {
            console.log("Recovery codes fetched:", codes);
            // Convert codes to string array for display
            var codeStrings = [];
            for (var i = 0; i < codes.length; i++) {
                codeStrings.push(String(codes[i]));
            }
            recoveryCodes = codeStrings;
        }
        onRecoveryCodesError: function(error) {
            console.error("Error fetching recovery codes:", error);
            // TODO: Show error message to user
            // Close dialog if it's open
            if (recoveryCodesDialog.visible)
                recoveryCodesDialog.close();

        }
    }

    ScrollView {
        id: scrollView

        anchors.fill: parent
        clip: true
        contentWidth: width

        ColumnLayout {
            // // Account type section
            // ColumnLayout {
            //     // CustomButton {
            //     //     text: "Pro Account"
            //     //     Layout.fillWidth: true
            //     //     font.pointSize: Themes.text_base
            //     //     icon {
            //     //         source: "qrc:assets/icons/rocket.svg"
            //     //         color: Themes.blue
            //     //         width: Themes.w_4
            //     //         height: Themes.h_4
            //     //     }
            //     //     background: Rectangle {
            //     //         color: "transparent"
            //     //         border.color: Themes.blue
            //     //         border.width: 1
            //     //         radius: Themes.rounded_sm
            //     //     }
            //     // }
            //     Layout.fillWidth: true
            //     spacing: Themes.m_4
            //     CustomText {
            //         text: "Account Type"
            //         Layout.fillWidth: true
            //         font {
            //             pointSize: Themes.text_lg
            //             bold: true
            //         }
            //     }
            // }

            spacing: Themes.m_6

            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: Themes.m_6
            }

            // Back button header
            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: Themes.h_12
                spacing: Themes.m_2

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
                    Component.onCompleted: {
                        profile.fetchRecoveryCodes();
                    }
                    onClicked: {
                        recoveryCodesDialog.open();
                    }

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

            // Actions section
            ColumnLayout {
                Layout.fillWidth: true
                spacing: Themes.m_4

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
                    text: user.username || ""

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
                        if (newUsernameField.text.trim() === "") {
                            console.error("Username cannot be empty");
                            return ;
                        }
                        profile.changeUsername(newUsernameField.text.trim());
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
                        if (currentPasswordField.text.trim() === "" || newPasswordField.text.trim() === "") {
                            console.error("Password fields cannot be empty");
                            return ;
                        }
                        if (newPasswordField.text !== confirmPasswordField.text) {
                            console.error("New passwords do not match");
                            return ;
                        }
                        profile.changePassword(currentPasswordField.text, newPasswordField.text);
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
                        if (firstNameField.text.trim() === "" || lastNameField.text.trim() === "") {
                            console.error("First name and last name cannot be empty");
                            return ;
                        }
                        profile.changeName(firstNameField.text.trim(), lastNameField.text.trim());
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
            // TODO: FIX THE DATA HERE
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
                            text: modelData.code
                            anchors.centerIn: parent
                            font.pointSize: Themes.text_base
                            font.family: "monospace"
                            font.strikeout: modelData.used
                            opacity: modelData.used ? 0.3 : 1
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
