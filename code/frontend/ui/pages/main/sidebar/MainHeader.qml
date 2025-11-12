import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import themes 1.0
import components 1.0

RowLayout {
    width: parent.width // Change from Layout.fillWidth

    CustomText {
        text: "Calendars"
        font.pointSize: Themes.text_base
        font.bold: true
    }

    Item {
        Layout.fillWidth: true // Spacer
    }

    Row {
        CustomButton {
            onClicked: {
                console.log("creating");
            }
            background:null
            icon{
                source: "qrc:assets/icons/square-pen.svg"
                color: Themes.text
            }
        }

    }

}
