import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import themes 1.0

Button {
    text: ""
    palette.buttonText: this.enabled ? Themes.text : Themes.subtext0

    font {
        pointSize: Themes.text_sm
        family: Themes.defaultFont
    }

    background: Rectangle {
        color: Themes.surface0
        radius: Themes.rounded_sm

        border {
            color: this.enabled ? Themes.lavender : Themes.surface0
        }

        Behavior on border.color {
            ColorAnimation {
                duration: Themes.duration_150
                easing.type: Easing.InOutQuad
            }

        }

    }

}
