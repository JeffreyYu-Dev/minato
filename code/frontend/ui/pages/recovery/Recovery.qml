import Minato 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

Item {
    property var loading: false
    property var username: ""
    property var recoveryCode: ""
    property var newPassword: ""
    property var confirmPassword: ""
    property var recoveryError: false
    property var recoverySuccess: false

    Auth {
        id: auth

        onRecoverySuccess: (success) => {
            if (success) {
                recoverySuccess = true;
                recoveryError = false;
                // Navigate back to login after a delay
                redirectTimer.start();
            } else {
                recoveryError = true;
                recoverySuccess = false;
            }
            loading = false;
        }
    }

    Timer {
        id: redirectTimer
        interval: 2000
        running: false
        onTriggered: {
            windowManager.navigateTo(WindowManager.Login);
        }
    }

    ColumnLayout {
        anchors.centerIn: parent
        spacing: Themes.m_4

        Row {
            spacing: Themes.m_1

            CustomText {
                text: qsTr("Minato")

                font {
                    weight: Themes.font_bold
                    underline: true
                    pointSize: Themes.text_4xl
                }

            }

            CustomText {
                text: qsTr("港")
                color: Themes.lavender

                font {
                    weight: Themes.font_bold
                    pointSize: Themes.text_4xl
                }

            }

        }

        Column {
            id: recoveryForm

            spacing: Themes.m_2
            width: 400

            Column {
                spacing: Themes.m_1

                Label {
                    text: qsTr("Username")
                    font.family: Themes.defaultFont
                    font.pointSize: Themes.text_base
                    color: recoveryError ? Themes.red : Themes.text
                    font.weight: Themes.font_bold
                }

                TextField {
                    width: recoveryForm.width
                    placeholderText: qsTr("Enter username")
                    font.family: Themes.defaultFont
                    font.pointSize: Themes.text_base
                    color: Themes.lavender
                    padding: Themes.p_2
                    placeholderTextColor: Themes.subtext0
                    onTextEdited: () => {
                        recoveryError = false;
                        username = this.text;
                        recoveryButton.enabled = username && recoveryCode && newPassword && confirmPassword && (newPassword === confirmPassword);
                    }

                    background: Rectangle {
                        radius: Themes.rounded_sm
                        border.color: recoveryError ? Themes.red : Themes.surface0
                        color: "transparent"
                    }

                }

            }

            Column {
                spacing: Themes.m_1

                Label {
                    text: qsTr("Recovery Code")
                    font.family: Themes.defaultFont
                    font.pointSize: Themes.text_base
                    color: recoveryError ? Themes.red : Themes.text
                    font.weight: Themes.font_bold
                }

                TextField {
                    width: recoveryForm.width
                    placeholderText: qsTr("Enter recovery code")
                    font.family: Themes.defaultFont
                    font.pointSize: Themes.text_base
                    color: Themes.lavender
                    padding: Themes.p_2
                    placeholderTextColor: Themes.subtext0
                    onTextEdited: () => {
                        recoveryError = false;
                        recoveryCode = this.text;
                        recoveryButton.enabled = username && recoveryCode && newPassword && confirmPassword && (newPassword === confirmPassword);
                    }

                    background: Rectangle {
                        radius: Themes.rounded_sm
                        border.color: recoveryError ? Themes.red : Themes.surface0
                        color: "transparent"
                    }

                }

            }

            Column {
                spacing: Themes.m_1

                Label {
                    font.family: Themes.defaultFont
                    text: qsTr("New Password")
                    font.pointSize: Themes.text_base
                    color: recoveryError ? Themes.red : Themes.text
                    font.weight: Themes.font_bold
                }

                TextField {
                    width: recoveryForm.width
                    placeholderText: qsTr("Enter new password")
                    font.pointSize: Themes.text_base
                    color: Themes.lavender
                    padding: Themes.p_2
                    echoMode: TextInput.Password
                    passwordMaskDelay: 500
                    placeholderTextColor: Themes.subtext0
                    onTextEdited: () => {
                        recoveryError = false;
                        newPassword = this.text;
                        recoveryButton.enabled = username && recoveryCode && newPassword && confirmPassword && (newPassword === confirmPassword);
                    }
                    font.family: Themes.defaultFont

                    background: Rectangle {
                        radius: Themes.rounded_sm
                        border.color: recoveryError ? Themes.red : Themes.surface0
                        color: "transparent"
                    }

                }

            }

            Column {
                spacing: Themes.m_1

                Label {
                    font.family: Themes.defaultFont
                    text: qsTr("Confirm New Password")
                    font.pointSize: Themes.text_base
                    color: recoveryError ? Themes.red : Themes.text
                    font.weight: Themes.font_bold
                }

                TextField {
                    width: recoveryForm.width
                    placeholderText: qsTr("Confirm new password")
                    font.pointSize: Themes.text_base
                    color: Themes.lavender
                    padding: Themes.p_2
                    echoMode: TextInput.Password
                    passwordMaskDelay: 500
                    placeholderTextColor: Themes.subtext0
                    onTextEdited: () => {
                        recoveryError = false;
                        confirmPassword = this.text;
                        recoveryButton.enabled = username && recoveryCode && newPassword && confirmPassword && (newPassword === confirmPassword);
                    }
                    font.family: Themes.defaultFont

                    background: Rectangle {
                        radius: Themes.rounded_sm
                        border.color: recoveryError ? Themes.red : Themes.surface0
                        color: "transparent"
                    }

                }

            }

            CustomText {
                visible: recoveryError
                text: qsTr("Invalid recovery code or passwords do not match")
                font.pointSize: Themes.text_sm
                color: Themes.red
                anchors.horizontalCenter: parent.horizontalCenter
            }

            CustomText {
                visible: recoverySuccess
                text: qsTr("Password reset successful! Redirecting to login...")
                font.pointSize: Themes.text_sm
                color: Themes.green
                anchors.horizontalCenter: parent.horizontalCenter
            }

            SignInOrUpButton {
                id: recoveryButton

                width: parent.width
                text: loading ? qsTr("Resetting...") : qsTr("Reset Password")
                topPadding: Themes.m_2
                bottomPadding: Themes.m_2
                enabled: username && recoveryCode && newPassword && confirmPassword && (newPassword === confirmPassword)
                font.family: Themes.defaultFont

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: () => {
                        if (newPassword !== confirmPassword) {
                            recoveryError = true;
                            return;
                        }
                        loading = true;
                        recoveryButton.enabled = false;
                        auth.useRecoveryCode(username, recoveryCode, newPassword);
                    }
                }

                font {
                    bold: true
                }

            }

            Row {
                spacing: Themes.m_1
                anchors.horizontalCenter: parent.horizontalCenter

                CustomText {
                    text: qsTr("Remember your password?")
                    font.pointSize: Themes.text_sm
                    color: Themes.subtext1
                    horizontalAlignment: Text.AlignHCenter
                }

                CustomText {
                    text: qsTr("Sign In")
                    color: Themes.subtext1
                    horizontalAlignment: Text.AlignHCenter

                    font {
                        underline: true
                        pointSize: Themes.text_sm
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            windowManager.pop();
                        }
                    }

                }

            }

        }

    }

}
