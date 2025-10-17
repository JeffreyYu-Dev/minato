import Minato 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

Item {
    property var username: ""
    property var password: ""

    anchors.fill: parent

    Auth {
        // if the login was successful navigate to calendar page
        // navigate to calendar page if successful

        id: auth

        onLoginSuccess: (sucess) => {
            // if the login failed let user retry
            if (!sucess)
                loginButton.enabled = true;
            else
                windowManager.push(calendar);
        }
    }

    ColumnLayout {
        anchors.centerIn: parent
        spacing: Themes.m_4

        RowLayout {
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
                    font.pixelSize: Themes.text_base
                    color: Themes.text
                    font.weight: Themes.font_bold
                }

                TextField {
                    width: loginForm.width
                    placeholderText: qsTr("Username")
                    font.pixelSize: Themes.text_base
                    color: Themes.lavender
                    padding: Themes.p_2
                    placeholderTextColor: Themes.text
                    onTextEdited: () => {
                        username = this.text;
                    }

                    background: Rectangle {
                        radius: Themes.rounded_sm
                        border.color: Themes.surface0
                        color: "transparent"
                    }

                }

            }

            Column {
                spacing: Themes.m_1

                Label {
                    text: qsTr("Password")
                    font.pixelSize: Themes.text_base
                    color: Themes.text
                    font.weight: Themes.font_bold
                }

                TextField {
                    width: loginForm.width
                    placeholderText: qsTr("password")
                    font.pixelSize: Themes.text_base
                    color: Themes.lavender
                    padding: Themes.p_2
                    echoMode: TextInput.Password
                    passwordMaskDelay: 500
                    placeholderTextColor: Themes.text
                    onTextEdited: () => {
                        password = this.text;
                    }

                    background: Rectangle {
                        radius: Themes.rounded_sm
                        border.color: Themes.surface0
                        color: "transparent"
                    }

                }

            }

            LoginButton {
                id: loginButton

                width: parent.width
                text: "Login"
                topPadding: Themes.m_2
                bottomPadding: Themes.m_2
                enabled: username && password

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: () => {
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
                    font.pointSize: Themes.text_xs
                    color: Themes.subtext1
                    horizontalAlignment: Text.AlignHCenter
                }

                CustomText {
                    text: qsTr("Sign up")
                    color: Themes.subtext1
                    horizontalAlignment: Text.AlignHCenter

                    font {
                        underline: true
                        pointSize: Themes.text_xs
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

        }

    }

}
