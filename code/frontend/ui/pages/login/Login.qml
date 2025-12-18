import Minato 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

Item {
    property var loading: false
    property var username: ""
    property var password: ""
    property var signInError: false

    // check if the user is already logged in
    // check if we have valid refresh token
    Component.onCompleted: {
        auth.autoLogin();
    }

    Auth {
        // if the login was successful navigate to calendar page
        // navigate to calendar page if successful
        id: auth

        onLoginSuccess: (success) => {
            if (success)
                windowManager.push(calendar);
            else
                signInError = !success;
            loading = false;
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
            id: loginForm

            spacing: Themes.m_2
            width: 400

            Column {
                spacing: Themes.m_1

                Label {
                    text: qsTr("Username")
                    font.family: Themes.defaultFont
                    font.pointSize: Themes.text_base
                    color: signInError ? Themes.red : Themes.text
                    font.weight: Themes.font_bold
                }

                TextField {
                    width: loginForm.width
                    placeholderText: qsTr("Username")
                    font.family: Themes.defaultFont
                    font.pointSize: Themes.text_base
                    color: Themes.lavender
                    padding: Themes.p_2
                    placeholderTextColor: Themes.subtext0
                    onTextEdited: () => {
                        signInError = false;
                        username = this.text;
                        loginButton.enabled = username && password;
                    }

                    background: Rectangle {
                        radius: Themes.rounded_sm
                        border.color: signInError ? Themes.red : Themes.surface0
                        color: "transparent"
                    }

                }

            }

            Column {
                spacing: Themes.m_1

                Label {
                    font.family: Themes.defaultFont
                    text: qsTr("Password")
                    font.pointSize: Themes.text_base
                    color: signInError ? Themes.red : Themes.text
                    font.weight: Themes.font_bold
                }

                TextField {
                    width: loginForm.width
                    placeholderText: qsTr("password")
                    font.pointSize: Themes.text_base
                    color: Themes.lavender
                    padding: Themes.p_2
                    echoMode: TextInput.Password
                    passwordMaskDelay: 500
                    placeholderTextColor: Themes.subtext0
                    onTextEdited: () => {
                        signInError = false;
                        password = this.text;
                        loginButton.enabled = username && password;
                    }
                    font.family: Themes.defaultFont

                    background: Rectangle {
                        radius: Themes.rounded_sm
                        border.color: signInError ? Themes.red : Themes.surface0
                        color: "transparent"
                    }

                }

            }

            SignInOrUpButton {
                id: loginButton

                width: parent.width
                text: loading ? qsTr("Loading") : qsTr("Login")
                topPadding: Themes.m_2
                bottomPadding: Themes.m_2
                enabled: username && password
                font.family: Themes.defaultFont

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: () => {
                        loading = true;
                        loginButton.enabled = false;
                        auth.signIn(username, password);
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
                    text: qsTr("Don't have an account?")
                    font.pointSize: Themes.text_sm
                    color: Themes.subtext1
                    horizontalAlignment: Text.AlignHCenter
                }

                CustomText {
                    text: qsTr("Sign up")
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
                            windowManager.push(signUp);
                        }
                    }

                }

            }

            Row {
                spacing: Themes.m_1
                anchors.horizontalCenter: parent.horizontalCenter


                CustomText {
                    text: qsTr("Forgot password?")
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
                            windowManager.push(recoveryPage);
                        }
                    }

                }

            }

        }

    }

}
