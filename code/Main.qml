import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import src 1.0
import themes 1.0

ApplicationWindow {
    id: app

    property bool isOpened: false

    visible: true
    width: 640
    height: 480
    title: qsTr("GroupUp")
    color: Themes.mantle

    StackView {
        id: windowManager

        anchors.fill: parent
        initialItem: login
    }

    Component {
        id: station

        Station {
        }

    }

    Component {
        id: login

        Login {
        }

    }

}
