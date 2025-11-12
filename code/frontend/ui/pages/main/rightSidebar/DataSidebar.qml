import Minato 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

Rectangle {
    property var today: new Date()
    property var todaysEvents: {
        var sourceEvents = calendarController.events;
        var events = [];
        var todayString = Qt.formatDate(today, "yyyy-MM-dd");
        for (var i = 0; i < sourceEvents.length; i++) {
            var event = sourceEvents[i];
            if (!event || !event.date)
                continue;

            var eventDateString = Qt.formatDate(event.date, "yyyy-MM-dd");
            if (eventDateString === todayString && event.startHour < 24)
                events.push(event);

        }
        events.sort(function(a, b) {
            return a.startHour - b.startHour;
        });
        return events;
    }

    function formatTime(hour) {
        var h = Math.floor(hour);
        var minutes = Math.round((hour - h) * 60);
        var minuteStr = minutes < 10 ? "0" + minutes : minutes.toString();
        if (h === 0)
            return "12:" + minuteStr + " AM";
        else if (h < 12)
            return h + ":" + minuteStr + " AM";
        else if (h === 12)
            return "12:" + minuteStr + " PM";
        else
            return (h - 12) + ":" + minuteStr + " PM";
    }

    visible: app.isOpened
    radius: Themes.rounded_sm
    Layout.fillHeight: true
    Layout.preferredWidth: 200
    color: Themes.base

    CalendarController {
        id: calendarController
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Themes.m_2
        spacing: Themes.m_2

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: Themes.h_8

            CustomText {
                text: qsTr("Today")
                font.pointSize: Themes.text_base
                font.weight: Themes.font_bold
                color: Themes.text
            }

            Item {
                Layout.fillWidth: true
            }

            CustomText {
                text: Qt.formatDate(today, "ddd, MMM d")
                font.pointSize: Themes.text_sm
                color: Themes.subtext0
            }

        }

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: Themes.rounded_sm
            color: Themes.surface0
            border.width: 1
            border.color: Themes.surface1

            ListView {
                id: eventListView

                anchors.fill: parent
                anchors.margins: Themes.m_1
                clip: true
                model: todaysEvents

                delegate: Rectangle {
                    required property var modelData

                    width: parent ? parent.width : 0
                    height: implicitHeight
                    radius: Themes.rounded_sm
                    color: Qt.rgba(Themes.lavender.r, Themes.lavender.g, Themes.lavender.b, 0.1)
                    border.width: 1
                    border.color: Themes.surface1
                    anchors.horizontalCenter: parent ? parent.horizontalCenter : undefined
                    anchors.margins: Themes.m_1

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: Themes.m_2
                        spacing: Themes.m_1

                        CustomText {
                            Layout.fillWidth: true
                            text: modelData.title || qsTr("Untitled Event")
                            font.pointSize: Themes.text_sm
                            font.weight: Themes.font_bold
                            color: Themes.text
                            elide: Text.ElideRight
                        }

                        CustomText {
                            Layout.fillWidth: true
                            text: formatTime(modelData.startHour) + " - " + formatTime(modelData.endHour)
                            font.pointSize: Themes.text_xs
                            color: Themes.subtext0
                        }

                        CustomText {
                            Layout.fillWidth: true
                            visible: modelData.location && modelData.location !== ""
                            text: modelData.location
                            font.pointSize: Themes.text_xs
                            color: Themes.subtext1
                            elide: Text.ElideRight
                        }

                        CustomText {
                            Layout.fillWidth: true
                            visible: modelData.description && modelData.description !== ""
                            text: modelData.description
                            font.pointSize: Themes.text_xs
                            color: Themes.subtext1
                            elide: Text.ElideRight
                        }

                    }

                }

                ScrollBar.vertical: ScrollBar {
                }

            }

            Column {
                anchors.centerIn: parent
                spacing: Themes.m_2
                visible: eventListView.count === 0

                CustomText {
                    text: qsTr("No events today")
                    font.pointSize: Themes.text_sm
                    color: Themes.subtext0
                    horizontalAlignment: Text.AlignHCenter
                    width: parent.width
                }

            }

        }

    }

}
