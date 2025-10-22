import Minato 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

Item {
    Auth {
        id: auth
    }

    Column {
        CustomButton {
            // Handle edit profile action

            text: "Logout"
            onClicked: {
                auth.logout();
            }
        }

    }

}
