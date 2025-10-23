import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

Item {
    property string name: ""
    property bool toggled: false
    property color categoryColour: getCategoryColour()

    function getCategoryColour() {
        return Themes.getRandomColourFromPalette();
    }

    function toggleCategory() {
        toggled = !toggled;
    }

    width: parent.width
    height: text.implicitHeight + Themes.p_1 * 2

    RowLayout {
        anchors.fill: parent

        CustomText {
            id: text

            padding: Themes.p_1
            text: parent.parent.name
            font.pointSize: Themes.text_sm
            opacity: toggled ? 1 : 0.3
            font.strikeout: !toggled
        }

        Item {
            Layout.fillWidth: true
        }

        Rectangle {
            width: Themes.w_2
            height: Themes.w_2
            radius: Themes.rounded_full
            color: categoryColour
        }

    }

    MouseArea {
        cursorShape: Qt.PointingHandCursor
        anchors.fill: parent
        onClicked: {
            parent.toggleCategory();
        }
    }

}
