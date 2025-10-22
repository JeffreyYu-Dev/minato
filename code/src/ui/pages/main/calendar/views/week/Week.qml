import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

ColumnLayout {
    anchors.fill: parent
    spacing: 0

    RowLayout {
        Layout.fillWidth: true

        CustomText {
            text: "GMT-04"
            Layout.preferredWidth: Themes.w_12
            Layout.alignment: Qt.AlignBottom
            horizontalAlignment: Text.AlignHCenter

            font {
                pointSize: Themes.text_xs
            }

        }

        Row {
            id: weekDayHeader

            property var currentDate: new Date()
            property var weekDayNumbers: getWeekDayNumbers(currentDate)

            function getWeekStart(date) {
                var d = new Date(date);
                var day = d.getDay();
                d.setDate(d.getDate() - day);
                return d;
            }

            function getWeekDayNumbers(date) {
                var weekStart = getWeekStart(date);
                var numbers = [];
                for (var i = 0; i < 7; i++) {
                    var d = new Date(weekStart);
                    d.setDate(weekStart.getDate() + i);
                    numbers.push(d.getDate());
                }
                return numbers;
            }

            Layout.fillWidth: true

            Repeater {
                model: 7

                Item {
                    width: parent.width / 7
                    height: day.implicitHeight

                    Rectangle {
                        width: 1
                        height: Themes.h_4
                        color: Themes.surface0

                        anchors {
                            left: parent.left
                            bottom: parent.bottom
                        }

                    }

                    Column {
                        id: day

                        width: parent.width
                        spacing: Themes.m_2

                        anchors {
                            horizontalCenter: parent.horizontalCenter
                        }

                        CustomText {
                            width: parent.width
                            text: ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"][index]
                            horizontalAlignment: Text.AlignHCenter

                            font {
                                pointSize: Themes.text_sm
                            }

                        }

                        CustomText {
                            width: parent.width
                            text: weekDayHeader.weekDayNumbers[index]
                            horizontalAlignment: Text.AlignHCenter
                            color: weekDayHeader.currentDate.getDate() === weekDayHeader.weekDayNumbers[index] ? Themes.lavender : Themes.subtext0

                            Rectangle {
                                anchors.centerIn: parent
                                width: Themes.w_6
                                height: Themes.h_6
                                color: weekDayHeader.currentDate.getDate() === weekDayHeader.weekDayNumbers[index] ? Qt.rgba(Themes.lavender.r, Themes.lavender.g, Themes.lavender.b, 0.3) : "transparent"
                                radius: Themes.rounded_full
                            }

                        }

                    }

                }

            }

        }

    }

    RowLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true

        Rectangle {
            Layout.fillHeight: true
            Layout.preferredWidth: Themes.w_12
            color: Themes.blue
        }

        Row {
            Layout.fillHeight: true
            Layout.fillWidth: true

            Repeater {
                model: 7

                // Each day column
                MouseArea {
                    id: dayColumn

                    property int dayIndex: index
                    property var events: []

                    width: parent.width / 7
                    height: parent.height
                    hoverEnabled: true

                    // Hour grid lines
                    Column {
                        anchors.fill: parent

                        Repeater {
                            model: 24

                            Item {
                                width: parent.width
                                height: Themes.h_16

                                Rectangle {
                                    width: 1
                                    height: parent.height
                                    color: Themes.surface0

                                    anchors {
                                        left: parent.left
                                    }

                                }

                                Rectangle {
                                    width: parent.width
                                    height: 1
                                    color: Themes.surface0

                                    anchors {
                                        top: parent.top
                                    }

                                }

                            }

                        }

                    }

                }

            }

        }

    }

}
