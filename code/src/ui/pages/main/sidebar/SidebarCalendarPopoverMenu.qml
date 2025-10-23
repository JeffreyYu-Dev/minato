import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

Menu {
    // Open upward
    // y: -height
    // Open to the right
    // x: parent.width
    // Open to the left
    // x: -width

    id: menu

    // Open downward (default)
    x: parent.width

    MenuItem {
        background: null
        text: "Create Category"
    }

    MenuItem {
        text: "Option 2"
    }

}
