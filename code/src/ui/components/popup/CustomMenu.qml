// CustomMenu.qml
Rectangle {
    id: menu

    property alias items: column.children

    function open() {
        visible = true;
    }

    function close() {
        visible = false;
    }

    width: 200
    height: column.height
    color: "white"
    border.color: "#ccc"
    radius: 4
    visible: false
    z: 100

    Column {
        id: column

        width: parent.width
    }

}
