// CustomMenuItem.qml
Rectangle {
    id: root

    property string text: ""

    signal clicked()

    width: parent.width
    height: 40
    color: mouseArea.containsMouse ? "#e0e0e0" : "white"

    Text {
        anchors.centerIn: parent
        text: root.text
        font.pixelSize: 14
    }

    MouseArea {
        id: mouseArea

        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.clicked()
    }

}
