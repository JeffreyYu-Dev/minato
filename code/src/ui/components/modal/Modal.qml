import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

Popup {
    id: root

    default property alias contentData: contentContainer.data

    modal: true
    anchors.centerIn: Overlay.overlay
    parent: Overlay.overlay
    width: parent.width * 0.6
    padding: Themes.m_4

    background: Rectangle {
        radius: Themes.rounded_lg
        color: Themes.base

        border {
            color: Themes.crust
            width: Themes.w_1 / 2
        }

    }

    Overlay.modal: Rectangle {
        color: Qt.rgba(0, 0, 0, 0.4)
    }

    contentItem: Item {
        id: contentContainer

        implicitHeight: childrenRect.height
    }

}
