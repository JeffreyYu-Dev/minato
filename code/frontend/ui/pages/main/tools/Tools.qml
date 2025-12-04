import Minato 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

// TOOLS
Rectangle {
    radius: Themes.rounded_sm
    Layout.alignment: Qt.AlignTop
    Layout.fillWidth: true
    Layout.preferredHeight: Themes.h_12
    color: Themes.base

    RowLayout {
        width: parent.width - Themes.m_4
        height: parent.height - Themes.m_4
        anchors.centerIn: parent

        RowLayout {
            // prev/next day - month - year buttons
            Layout.fillHeight: true

            CustomButton {
                Layout.fillHeight: true
                Layout.preferredWidth: height
                text: "<"
                font.bold: true
                onClicked: {
                    calendarContainer.openRightSideBar = !calendarContainer.openRightSideBar;
                }
            }

            CustomButton {
                // calendarContainer.openRightSideBar = !calendarContainer.openRightSideBar;

                Layout.fillHeight: true
                Layout.preferredWidth: height
                text: ">"
                font.bold: true
                onClicked: {
                }
            }

            CustomText {
                text: "December 2025"
            }

        }

    }

}
