import Minato 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

MenuItem {
    // color when hovered
    // highlight when active

    id: root

    property string buttonText

    signal menuItemClicked()

    width: parent.width
    padding: Themes.p_2
    onTriggered: menuItemClicked()

    background: Rectangle {
        color: root.highlighted ? Qt.rgba(Themes.surface0.r, Themes.surface0.g, Themes.surface0.b, 0.3) : "transparent" // otherwise transparent
        radius: Themes.rounded_sm

        anchors {
            margins: Themes.m_1 / 2
            fill: parent
        }

    }

    contentItem: CustomText {
        text: buttonText
        color: Themes.subtext0

        font {
            pointSize: Themes.text_sm
        }

    }

}
