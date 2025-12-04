import Minato 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

Rectangle {
    // TODO: change events tab to a book icon maybe?

    property int sidebarWidth: 200
    property int selectedTab: 0
    property var tabs: [{
        "title": "Events/Tasks",
        "icon": {
            "src": "qrc:assets/icons/calendar",
            "colour": Themes.lavender
        },
        "component": upcoming
    }, {
        "title": "Conflicts",
        "icon": {
            "src": "qrc:assets/icons/blend",
            "colour": Themes.maroon
        },
        "component": conflicts
    }, {
        "title": "AI SCHEDULER",
        "icon": {
            "src": "qrc:assets/icons/blend",
            "colour": Themes.green
        },
        "component": aiScheduler
    }]

    Layout.fillHeight: true
    Layout.preferredWidth: sidebarWidth

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        Rectangle {
            clip: true // Add this line
            Layout.alignment: Qt.AlignTop
            Layout.fillWidth: true
            Layout.preferredHeight: Themes.h_8
            color: Themes.surface0
            topRightRadius: Themes.rounded
            topLeftRadius: Themes.rounded

            // tabs
            RowLayout {
                id: tabRow

                spacing: 0
                anchors.fill: parent

                Repeater {
                    model: tabs

                    Button {
                        property bool isSelected: selectedTab === index

                        Layout.fillWidth: true
                        Layout.preferredHeight: parent.height
                        onClicked: {
                            selectedTab = index;
                        }

                        HoverHandler {
                            cursorShape: Qt.PointingHandCursor
                        }

                        icon {
                            name: modelData.title
                            source: modelData.icon.src
                            color: isSelected ? modelData.icon.colour : Themes.text
                        }

                        background: Rectangle {
                            color: isSelected ? Themes.base : "transparent"
                            topRightRadius: index === tabs.length - 1 ? Themes.rounded : 0
                            topLeftRadius: index === 0 ? Themes.rounded : 0
                        }

                    }

                }

            }

        }

        Rectangle {
            // content
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: Themes.base
            bottomRightRadius: Themes.rounded
            bottomLeftRadius: Themes.rounded

            Item {
                anchors.fill: parent
                anchors.margins: Themes.m_2

                Loader {
                    id: dataSidebarLoader

                    width: parent.width
                    height: parent.height
                    sourceComponent: tabs[selectedTab].component
                }

            }

            Component {
                id: upcoming

                CustomText {
                    text: "upcoming"
                }

            }

            Component {
                id: conflicts

                CustomText {
                    text: "conflicts"
                }

            }

            Component {
                id: aiScheduler

                CustomText {
                    text: "aiScheduler"
                }

            }

        }

    }

}
