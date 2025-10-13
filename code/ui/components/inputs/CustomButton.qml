import QtQuick
import QtQuick.Controls
import groupUp 1.0
import themes 1.0

Button {
    id: customButton
    text: ""
    font{
        pointSize: Themes.text_sm
        family: Themes.defaultFont
    }



    palette.buttonText: Themes.text
    background: Rectangle {
        color: customButton.hovered ? Themes.surface1 : Themes.surface0

        Behavior on color{
             ColorAnimation{
                duration:Themes.duration_150
                easing.type:Easing.InOutQuad
             }
        }

        radius: Themes.rounded_sm
    }

    MouseArea {
        anchors.fill:parent
        hoverEnabled:true
        cursorShape: Qt.PointingHandCursor
    }
}
