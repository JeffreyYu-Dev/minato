import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

Item {
    // ColumnLayout {
    //     anchors.fill: parent
    //     Loader {
    //         Layout.fillWidth: true
    //         sourceComponent: dayOfWeek
    //     }
    //     Loader {
    //         Layout.fillWidth: true
    //         Layout.fillHeight: true
    //         sourceComponent: weekView
    //     }
    // }

    anchors {
        fill: parent
        margins: Themes.m_1
    }

    Week {
    }

}
