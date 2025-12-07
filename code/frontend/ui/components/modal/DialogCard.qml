import QtQuick
import QtQuick.Layouts
import themes 1.0

Rectangle {
    id: root

    property alias contentItem: contentContainer
    property real contentImplicitHeight: 0
    property real contentImplicitWidth: 0
    property real maximumWidth: 900
    property real defaultWidth: 700
    default property alias contentData: contentContainer.data

    z: 9999
    implicitWidth: {
        if (parent) {
            var preferredWidth = contentImplicitWidth > 0 ? contentImplicitWidth : defaultWidth;
            var maxAllowed = Math.min(parent.width - Themes.w_16, maximumWidth);
            return Math.min(preferredWidth, maxAllowed);
        }
        return maximumWidth;
    }
    implicitHeight: contentImplicitHeight + Themes.m_8
    radius: Themes.rounded_lg
    color: Themes.surface1
    border.width: 1
    border.color: Themes.surface0

    Item {
        id: contentContainer

        anchors.fill: parent
        anchors.margins: Themes.m_4
    }

}
