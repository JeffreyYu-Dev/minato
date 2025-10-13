import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import src 1.0
import themes 1.0
import components 1.0

RowLayout {
    anchors.fill: parent
    spacing: 0

    SidebarContainer {
        Layout.preferredWidth: 200
        Layout.fillHeight: true
    }

    RowLayout {
        Layout.margins: Themes.m_2
        Layout.leftMargin: Themes.m_0
        Layout.preferredHeight: parent.height
        Layout.preferredWidth: parent.width

        ColumnLayout {
            Layout.preferredHeight: parent.height
            Layout.preferredWidth: parent.width

            // TOOLS
            Rectangle {
                radius: Themes.rounded_sm
                Layout.alignment: Qt.AlignTop
                Layout.fillWidth: true
                Layout.preferredHeight: Themes.h_12
                color: Themes.base

                Row {
                    anchors.fill: parent

                    CustomButton {
                        text: "import"
                        font.pointSize: Themes.text_sm
                        onClicked: {
                            app.isOpened = !app.isOpened;
                        }
                    }

                }

            }

            // CALENDAR
            Rectangle {
                radius: Themes.rounded_sm
                Layout.fillHeight: true
                Layout.fillWidth: true
                color: Themes.base
                CustomText{
                    text:"LOGIN()"
                }

            }

        }

        // DATA VIEW
        Rectangle {
            visible: app.isOpened
            radius: Themes.rounded_sm
            Layout.fillHeight: true
            Layout.preferredWidth: 200
            color: Themes.base
        }

    }

}
