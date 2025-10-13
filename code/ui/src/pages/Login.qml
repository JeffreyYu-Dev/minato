import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

Item {
    anchors.fill: parent

    ColumnLayout {
        anchors.centerIn: parent
        spacing: Themes.m_4

        RowLayout {
            CustomText {
                text: "Minato"
                font {
                    weight: Themes.font_bold
                    underline: true
                    pointSize: Themes.text_4xl
                }
            }

            CustomText {
                text: "港"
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
                    text: "Username"
                    font.pixelSize: Themes.text_base
                    color: Themes.text
                    font.weight: Themes.font_bold
                }

                TextField {
                    width: loginForm.width
                    placeholderText: "Username"
                    font.pixelSize: Themes.text_base
                    color: Themes.blue
                    padding: Themes.p_2
                    placeholderTextColor: Themes.text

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
                    text: "Password"
                    font.pixelSize: Themes.text_base
                    color: Themes.text
                    font.weight: Themes.font_bold
                }

                TextField {
                    width: loginForm.width
                    placeholderText: "password"
                    font.pixelSize: Themes.text_base
                    color: Themes.blue
                    padding: Themes.p_2
                    echoMode: TextInput.Password
                    passwordMaskDelay: 500
                    placeholderTextColor: Themes.text

                    background: Rectangle {
                        radius: Themes.rounded_sm
                        border.color: Themes.surface0
                        color: "transparent"
                    }
                }
            }

            CustomButton {
                width:parent.width
                text: "Login"
                font{
                    bold:true
                }
                topPadding:Themes.m_2
                bottomPadding:Themes.m_2
            }
        }
    }
}
