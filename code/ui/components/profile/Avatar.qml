import QtQuick
import themes 1.0

// replace with image
// if not logged in default mauve background
// user disconnects use mauve background
Rectangle {
    height: Themes.h_8
    width: Themes.w_8
    color: Themes.mauve
    radius: Themes.rounded_full
    onStateChanged: () => {
    }

    Rectangle {
        color: "transparent"
        anchors.centerIn: parent
        width: parent.width + Themes.w_2
        height: parent.height + Themes.h_2
        border.color: Themes.lavender
        border.width: Themes.w_1 / 2
        radius: Themes.rounded_full
    }

}
