import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

Popup {
    id: root

    property real relativeWidth: 0.6
    property real maxWidth: -1
    property real maxHeight: -1
    readonly property real contentWidthAvailable: width - padding * 2

    default property alias contentData: contentContainer.data

    modal: true
    anchors.centerIn: Overlay.overlay
    parent: Overlay.overlay
    width: {
        if (!parent)
            return 0;

        var target = parent.width * relativeWidth;
        if (maxWidth > 0)
            target = Math.min(target, maxWidth);
        return target;
    }
    height: {
        if (!parent)
            return contentContainer.implicitHeight + padding * 2;

        var target = contentContainer.implicitHeight + padding * 2;
        if (maxHeight > 0)
            target = Math.min(target, maxHeight);
        if (target > parent.height)
            target = parent.height * 0.95;
        return target;
    }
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

        width: root.contentWidthAvailable
        implicitHeight: childrenRect.height
    }

}
