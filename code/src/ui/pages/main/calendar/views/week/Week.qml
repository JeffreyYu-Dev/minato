import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

ColumnLayout {
    spacing: 0

    anchors {
        fill: parent
        margins: Themes.m_2
        leftMargin: 0
    }

    RowLayout {
        id: header

        function getMonth(month) {
            var months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
            return months[month];
        }

        Layout.fillWidth: true

        Item {
            Layout.preferredWidth: Themes.w_12
            Layout.fillHeight: true

            CustomText {
                text: header.getMonth(weekDayHeader.currentDate.getMonth())
                color: Themes.lavender

                anchors {
                    top: parent.top
                    topMargin: Themes.m_2
                    horizontalCenter: parent.horizontalCenter
                }

                font {
                    pointSize: Themes.text_sm
                    bold: true
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: Themes.w_6 + Themes.w_1
                    height: Themes.h_6 + Themes.h_1
                    color: Qt.rgba(Themes.lavender.r, Themes.lavender.g, Themes.lavender.b, 0.3)
                    radius: Themes.rounded_full
                }

            }

            CustomText {
                text: "GMT-04"

                anchors {
                    bottom: parent.bottom
                    horizontalCenter: parent.horizontalCenter
                }

                font {
                    pointSize: Themes.text_xs
                }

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
                    height: day.implicitHeight + Themes.h_2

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
                            color: weekDayHeader.currentDate.getDate() === weekDayHeader.weekDayNumbers[index] ? Themes.lavender : Themes.subtext0

                            font {
                                pointSize: Themes.text_sm
                            }

                        }

                        CustomText {
                            width: parent.width
                            text: weekDayHeader.weekDayNumbers[index] === 1 ? header.getMonth(weekDayHeader.currentDate.getMonth() === 0 ? weekDayHeader.currentDate.getMonth() : weekDayHeader.currentDate.getMonth() + 1) + " " + weekDayHeader.weekDayNumbers[index] : weekDayHeader.weekDayNumbers[index]
                            horizontalAlignment: Text.AlignHCenter
                            color: weekDayHeader.currentDate.getDate() === weekDayHeader.weekDayNumbers[index] ? Themes.lavender : Themes.subtext0

                            font {
                                bold: true
                            }

                            Rectangle {
                                anchors.centerIn: parent
                                width: Themes.w_6 + Themes.w_1
                                height: Themes.h_6 + Themes.h_1
                                color: weekDayHeader.currentDate.getDate() === weekDayHeader.weekDayNumbers[index] ? Qt.rgba(Themes.lavender.r, Themes.lavender.g, Themes.lavender.b, 0.3) : "transparent"
                                radius: Themes.rounded_full
                            }

                        }

                    }

                }

            }

        }

    }

    ScrollView {
        id: scrollView

        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        

        Flickable {
            id: flickable

            contentHeight: Themes.h_10 * 24
            contentWidth: parent.width
            boundsBehavior: Flickable.StopAtBounds

            RowLayout {
                width: parent.width
                height: parent.height

                Column {
                    property var hourLabels: getHourLabels()

                    function getHourLabels() {
                        var hours = [];
                        for (var i = 0; i < 24; i++) {
                            if (i === 0)
                                hours.push("12 AM");
                            else if (i < 12)
                                hours.push(i + " AM");
                            else if (i === 12)
                                hours.push("12 PM");
                            else
                                hours.push((i - 12) + " PM");
                        }
                        return hours;
                    }

                    Layout.fillHeight: true
                    Layout.preferredWidth: Themes.w_12
                    spacing: 0

                    Repeater {
                        model: parent.hourLabels

                        Item {
                            width: parent.width
                            height: Themes.h_10

                            CustomText {
                                color: modelData === "12 AM" ? "transparent" : Themes.text
                                width: parent.width
                                horizontalAlignment: Text.AlignHCenter
                                text: modelData
                                anchors.top: parent.top
                                anchors.topMargin: -height / 2

                                font {
                                    pointSize: Themes.text_xs
                                }

                            }

                        }

                    }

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

                            function formatTime12Hour(hour) {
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

                            width: parent.width / 7
                            height: parent.height
                            hoverEnabled: true
                            preventStealing: true // Prevent Flickable from stealing mouse events
                            onPressed: function(mouse) {
                                flickable.interactive = false;
                                var clampedY = Math.max(0, Math.min(mouse.y, height));
                                eventCreator.startY = clampedY;
                                eventCreator.y = clampedY;
                                // eventCreator.x = 5;
                                eventCreator.width = width - 12;
                                eventCreator.height = 0;
                                eventCreator.startTime = (clampedY / height) * 24;
                                eventCreator.endTime = eventCreator.startTime;
                                eventCreator.visible = true;
                            }
                            onPositionChanged: function(mouse) {
                                if (pressed) {
                                    // Clamp mouse position to column bounds
                                    var clampedY = Math.max(0, Math.min(mouse.y, height));
                                    var minY = Math.min(eventCreator.startY, clampedY);
                                    var maxY = Math.max(eventCreator.startY, clampedY);
                                    // Snap to 15-minute increments
                                    var cellHeight = height / 24 / 4;
                                    minY = Math.floor(minY / cellHeight) * cellHeight;
                                    maxY = Math.ceil(maxY / cellHeight) * cellHeight;
                                    // Final clamp after snapping
                                    minY = Math.max(0, minY);
                                    maxY = Math.min(maxY, height);
                                    eventCreator.y = minY;
                                    eventCreator.height = maxY - minY;
                                    eventCreator.startTime = (minY / height) * 24;
                                    eventCreator.endTime = (maxY / height) * 24;
                                }
                            }
                            onReleased: function(mouse) {
                                flickable.interactive = true;
                                if (eventCreator.height > 0) {
                                    // Ensure times are within 0-24 range
                                    var startTime = Math.max(0, Math.min(eventCreator.startTime, 24));
                                    var endTime = Math.max(0, Math.min(eventCreator.endTime, 24));
                                    var newEvent = {
                                        "title": formatTime12Hour(startTime) + " - " + formatTime12Hour(endTime),
                                        "startTime": startTime,
                                        "endTime": endTime
                                    };
                                    events.push(newEvent);
                                    eventsChanged();
                                    console.log("Event created on day", dayIndex, ":", newEvent.title);
                                }
                                eventCreator.visible = false;
                            }

                            // Hour grid lines
                            Column {
                                anchors.fill: parent

                                Repeater {
                                    model: 24

                                    Item {
                                        width: parent.width
                                        height: Themes.h_10

                                        Rectangle {
                                            width: 1
                                            height: parent.height
                                            color: Themes.surface0
                                            anchors.left: parent.left
                                        }

                                        Rectangle {
                                            width: parent.width
                                            height: 1
                                            color: Themes.surface0
                                            anchors.top: parent.top
                                        }

                                        Rectangle {
                                            width: Themes.m_2
                                            height: 1
                                            color: Themes.surface0
                                            visible: dayIndex == 0
                                            anchors.right: parent.left
                                        }

                                    }

                                }

                            }

                            Item {
                                anchors.fill: parent

                                Repeater {
                                    model: dayColumn.events

                                    Rectangle {
                                        y: modelData.startTime * (dayColumn.height / 24)
                                        width: dayColumn.width - 12
                                        height: (modelData.endTime - modelData.startTime) * (dayColumn.height / 24)
                                        color: Themes.lavender
                                        radius: Themes.rounded_sm

                                        Text {
                                            anchors.centerIn: parent
                                            text: modelData.title
                                            elide: Text.ElideRight
                                            width: parent.width - 10
                                            horizontalAlignment: Text.AlignHCenter

                                            font {
                                                pointSize: Themes.text_xs
                                            }

                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                console.log("Event clicked:", modelData.title);
                                            }
                                        }

                                    }

                                }

                            }

                            // event creation
                            Rectangle {
                                id: eventCreator

                                property real startY: 0
                                property real startTime: 0
                                property real endTime: 0

                                visible: false
                                color: Themes.lavender
                                radius: Themes.rounded_sm

                                CustomText {
                                    anchors.centerIn: parent
                                    text: formatTime12Hour(eventCreator.startTime) + " - " + formatTime12Hour(eventCreator.endTime)

                                    font {
                                        pointSize: Themes.text_xs
                                    }

                                }

                                Behavior on height {
                                    NumberAnimation {
                                        duration: Themes.duration_75
                                        easing.type: Easing.OutQuad
                                    }

                                }

                            }

                            // time arm
                            Rectangle {
                                property date currentTime: new Date()
                                property real hourHeight: Themes.h_10

                                visible: weekDayHeader.currentDate.getDate() === weekDayHeader.weekDayNumbers[index]
                                width: dayColumn.width
                                height: Themes.h_1 / 2
                                radius: Themes.rounded_sm
                                color: Themes.rosewater
                                y: {
                                    var hours = currentTime.getHours();
                                    var minutes = currentTime.getMinutes();
                                    var y = (hours + minutes / 60) * hourHeight;
                                    return y;
                                }

                                Timer {
                                    interval: 60000
                                    running: true
                                    repeat: true
                                    onTriggered: {
                                        parent.currentTime = new Date();
                                    }
                                }

                                Rectangle {
                                    color: Themes.rosewater
                                    width: Themes.w_2
                                    height: Themes.h_2
                                    radius: Themes.rounded_full
                                    anchors.horizontalCenter: parent.left
                                    anchors.verticalCenter: parent.verticalCenter
                                }

                                // Smooth animation when y changes
                                Behavior on y {
                                    NumberAnimation {
                                        duration: 200
                                        easing.type: Easing.InOutQuad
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
