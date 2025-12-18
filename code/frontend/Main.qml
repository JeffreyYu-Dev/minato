import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import pages 1.0
import themes 1.0

Window {
    id: app

    visible: true
    width: 900
    height: 600
    title: qsTr("Minato")
    color: Themes.mantle

    StackView {
        id: windowManager

        anchors.fill: parent
        initialItem: login

        pushEnter: Transition {
        }

        pushExit: Transition {
        }

        popEnter: Transition {
        }

        popExit: Transition {
        }

    }

    Component {
        id: calendar

        CalendarContainer {
        }

    }

    Component {
        id: login

        Login {
        }

    }

    Component {
        id: signUp

        Register {
        }

    }

    Component {
        id: profilePage

        Profile {
        }

    }

    Component {
        id: recoveryPage

        Recovery {
        }

    }

}
