import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

Menu {
    id: root

    property int offset: 0

    width: 200
    x: parent.width + offset
    modal: true

    Overlay.modal: Rectangle {
        color: "transparent"
    }

    background: Rectangle {
        anchors.fill: parent
        color: Themes.base
        border.color: Themes.crust
        radius: Themes.rounded_lg
    }

}
