import QtQuick
import QtQuick.Controls
import themes 1.0

Button {
    readonly property var variants: {
        "default": {
        }
    }
    property string variant: "default"
    property color customBackgroundColor

    text: ""
    palette.buttonText: Themes.text

    font {
        pointSize: Themes.text_sm
        family: Themes.defaultFont
    }

    icon {
        width: Themes.w_4
        height: Themes.h_4
    }

    background: Rectangle {
        color: this.hovered ? Themes.surface1 : Themes.surface0
        radius: Themes.rounded_sm

        Behavior on color {
            ColorAnimation {
                duration: Themes.duration_150
                easing.type: Easing.InOutQuad
            }

        }

    }

}
