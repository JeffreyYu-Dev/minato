import Minato 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

Item {
    property var username: ""
    property var password: ""
    property var firstname: ""
    property var lastname: ""

    anchors.fill: parent

    Auth {
        // if the sign up was successful navigate to calendar page
        // navigate to calendar page if successful

        id: auth

        onSignUpSuccess: (sucess) => {
        }
    }

    ColumnLayout {
        Column {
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

        }

    }

}
