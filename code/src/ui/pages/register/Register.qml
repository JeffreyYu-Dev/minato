import Minato 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

// TODO: add field validation
// TODO: add errors and loading states
Item {
    property var loading: false
    property var signInError: false
    property var username: ""
    property var password: ""
    property var confirmPassword: ""
    property var firstname: ""
    property var lastname: ""

    Auth {
        // if the sign up was successful navigate to calendar page
        // navigate to calendar page if successful

        id: auth

        onSignUpSuccess: (sucess) => {
            if (sucess)
                windowManager.push(calendar);
            else
                signInError = !sucess;
            loading = false;
        }
    }

    Column {
        id: registerForm

        spacing: Themes.m_2
        width: 400
        anchors.centerIn: parent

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

        RowLayout {
            spacing: Themes.m_2
            width: parent.width

            Column {
                spacing: Themes.m_2
                width: parent.width / 2 - Themes.m_1

                Label {
                    text: qsTr("First Name")
                    font.pointSize: Themes.text_base
                    color: Themes.text
                    font.weight: Themes.font_bold
                }

                TextField {
                    width: parent.width
                    placeholderText: qsTr("John")
                    font.pointSize: Themes.text_base
                    color: Themes.lavender
                    padding: Themes.p_2
                    placeholderTextColor: Themes.subtext0
                    font.family: Themes.defaultFont
                    onTextEdited: () => {
                        firstname = this.text;
                    }

                    background: Rectangle {
                        radius: Themes.rounded_sm
                        border.color: Themes.surface0
                        color: "transparent"
                    }

                }

            }

            Column {
                spacing: Themes.m_2
                width: parent.width / 2 - Themes.m_1

                Label {
                    text: qsTr("Last Name")
                    font.pointSize: Themes.text_base
                    color: Themes.text
                    font.weight: Themes.font_bold
                }

                TextField {
                    width: parent.width
                    placeholderText: qsTr("Doe")
                    font.pointSize: Themes.text_base
                    color: Themes.lavender
                    padding: Themes.p_2
                    placeholderTextColor: Themes.subtext0
                    font.family: Themes.defaultFont
                    onTextEdited: () => {
                        lastname = this.text;
                    }

                    background: Rectangle {
                        radius: Themes.rounded_sm
                        border.color: Themes.surface0
                        color: "transparent"
                    }

                }

            }

        }

        Column {
            spacing: Themes.m_1

            Label {
                text: qsTr("Username")
                font.pointSize: Themes.text_base
                color: Themes.text
                font.weight: Themes.font_bold
            }

            TextField {
                width: registerForm.width
                placeholderText: qsTr("acme")
                font.pointSize: Themes.text_base
                color: Themes.lavender
                padding: Themes.p_2
                placeholderTextColor: Themes.subtext0
                font.family: Themes.defaultFont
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
                font.pointSize: Themes.text_base
                color: Themes.text
                font.weight: Themes.font_bold
            }

            TextField {
                width: registerForm.width
                placeholderText: qsTr("password")
                font.pointSize: Themes.text_base
                color: Themes.lavender
                padding: Themes.p_2
                placeholderTextColor: Themes.subtext0
                font.family: Themes.defaultFont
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

        Column {
            spacing: Themes.m_1

            Label {
                text: qsTr("Confirm Password")
                font.pointSize: Themes.text_base
                color: Themes.text
                font.weight: Themes.font_bold
            }

            TextField {
                width: registerForm.width
                placeholderText: qsTr("confirm password")
                font.pointSize: Themes.text_base
                color: Themes.lavender
                padding: Themes.p_2
                placeholderTextColor: Themes.subtext0
                font.family: Themes.defaultFont
                onTextEdited: () => {
                    confirmPassword = this.text;
                }

                background: Rectangle {
                    radius: Themes.rounded_sm
                    border.color: Themes.surface0
                    color: "transparent"
                }

            }

        }

        SignInOrUpButton {
            id: signInButton

            width: parent.width
            text: qsTr("Sign Up")
            topPadding: Themes.m_2
            bottomPadding: Themes.m_2
            enabled: username && password && confirmPassword && firstname && lastname && (password === confirmPassword)
            font.family: Themes.defaultFont

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: () => {
                    loading = true;
                    signInButton.enabled = false;
                    auth.signUp(username, password, firstname, lastname);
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
                text: qsTr("Have an account?")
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
                        windowManager.push(login);
                    }
                }

            }

        }

    }

}
