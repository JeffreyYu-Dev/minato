import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

ColumnLayout {
    id: day

    property var displayedDate: new Date()

    signal weekClicked(var date)
    signal monthClicked(var date)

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

        function getDayName(day) {
            var days = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"];
            return days[day];
        }

        function previousDay() {
            var newDate = new Date(day.displayedDate);
            newDate.setDate(newDate.getDate() - 1);
            day.displayedDate = newDate;
        }

        function nextDay() {
            var newDate = new Date(day.displayedDate);
            newDate.setDate(newDate.getDate() + 1);
            day.displayedDate = newDate;
        }

        Layout.fillWidth: true
        spacing: 0

        // Spacer to align with hour labels column below
        Item {
            Layout.preferredWidth: Themes.w_12
            Layout.fillHeight: true
        }

        // Centered day navigation
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: Themes.h_12
            Layout.alignment: Qt.AlignHCenter

            CustomButton {
                text: "‹"
                Layout.preferredWidth: Themes.w_12
                Layout.preferredHeight: Themes.h_12
                onClicked: header.previousDay()

                background: Rectangle {
                    color: parent.hovered ? Themes.surface1 : Themes.surface0
                    radius: Themes.rounded_sm
                }

            }

            MouseArea {
                Layout.fillWidth: true
                Layout.preferredHeight: Themes.h_12
                onClicked: {
                    day.weekClicked(day.displayedDate);
                }
                cursorShape: Qt.PointingHandCursor

                Column {
                    anchors.centerIn: parent
                    spacing: Themes.m_1

                    CustomText {
                        text: header.getDayName(day.displayedDate.getDay())
                        color: Themes.text
                        anchors.horizontalCenter: parent.horizontalCenter
                        horizontalAlignment: Text.AlignHCenter

                        font {
                            pointSize: Themes.text_sm
                        }

                    }

                    CustomText {
                        text: header.getMonth(day.displayedDate.getMonth()) + " " + day.displayedDate.getDate() + ", " + day.displayedDate.getFullYear()
                        color: Themes.lavender
                        anchors.horizontalCenter: parent.horizontalCenter
                        horizontalAlignment: Text.AlignHCenter

                        font {
                            pointSize: Themes.text_base
                            bold: true
                        }

                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width + Themes.w_2
                            height: Themes.h_6 + Themes.h_1
                            color: Qt.rgba(Themes.lavender.r, Themes.lavender.g, Themes.lavender.b, 0.3)
                            radius: Themes.rounded_full
                        }

                    }

                }

            }

            CustomButton {
                text: "›"
                Layout.preferredWidth: Themes.w_12
                Layout.preferredHeight: Themes.h_12
                onClicked: header.nextDay()

                background: Rectangle {
                    color: parent.hovered ? Themes.surface1 : Themes.surface0
                    radius: Themes.rounded_sm
                }

            }

        }

        // Spacer
        Item {
            Layout.preferredWidth: Themes.w_12
            Layout.fillHeight: true
        }

    }

    ScrollView {
        id: scrollView

        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true

        Flickable {
            id: flickable

            contentHeight: Math.max(Themes.h_12 * 24, scrollView.height / 24)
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
                            height: Math.max(Themes.h_12, scrollView.height / 24)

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

                MouseArea {
                    id: dayColumn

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

                    Layout.fillHeight: true
                    Layout.fillWidth: true
                    hoverEnabled: true
                    preventStealing: true
                    onPressed: (mouse) => {
                        flickable.interactive = false;
                        var clampedY = Math.max(0, Math.min(mouse.y, height));
                        var cellHeight = height / 24 / 4;
                        var roundedY = Math.floor(clampedY / cellHeight) * cellHeight;
                        roundedY = Math.max(0, Math.min(roundedY, height));
                        eventCreator.y = roundedY;
                        eventCreator.startTime = (roundedY / height) * 24;
                        eventCreator.height = (15 / 60 / 24) * height;
                        eventCreator.endTime = eventCreator.startTime + (15 / 60);
                        eventCreator.visible = true;
                    }
                    onPositionChanged: (mouse) => {
                        if (!pressed)
                            return ;

                        var clampedY = Math.max(0, Math.min(mouse.y, height));
                        var minY = Math.min(eventCreator.y, clampedY);
                        var maxY = Math.max(eventCreator.y, clampedY);
                        var cellHeight = height / 24 / 4;
                        minY = Math.floor(minY / cellHeight) * cellHeight;
                        maxY = Math.ceil(maxY / cellHeight) * cellHeight;
                        minY = Math.max(0, minY);
                        maxY = Math.min(maxY, height);
                        eventCreator.y = minY;
                        eventCreator.height = maxY - minY;
                        eventCreator.startTime = (minY / height) * 24;
                        eventCreator.endTime = (maxY / height) * 24;
                    }
                    onReleased: (mouse) => {
                        flickable.interactive = true;
                        var startTime = Math.max(0, Math.min(eventCreator.startTime, 24));
                        var endTime = Math.max(0, Math.min(eventCreator.endTime, 24));
                        eventCreatorModal.open();
                    }

                    // grid
                    Column {
                        anchors.fill: parent

                        Repeater {
                            model: 24

                            Item {
                                width: parent.width
                                height: Math.max(Themes.h_12, scrollView.height / 24)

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
                                    anchors.right: parent.left
                                }

                            }

                        }

                    }

                    // Event creator preview
                    Rectangle {
                        id: eventCreator

                        property real startTime: 0
                        property real endTime: 0

                        x: 0
                        y: 0
                        width: parent.width
                        height: 0
                        color: Themes.lavender
                        opacity: 0.5
                        visible: false
                        radius: Themes.rounded_sm
                    }

                }

            }

        }

        // Event creator modal (similar to Week view)
        Modal {
            id: eventCreatorModal

            width: 400

            ColumnLayout {
                width: parent.width
                spacing: Themes.m_4

                CustomText {
                    text: "Create Event"
                    Layout.fillWidth: true

                    font {
                        pointSize: Themes.text_xl
                        bold: true
                    }

                }

                Column {
                    Layout.fillWidth: true
                    spacing: Themes.m_1

                    CustomText {
                        text: "Time"
                        color: Themes.subtext0

                        font {
                            pointSize: Themes.text_sm
                        }

                    }

                    CustomText {
                        text: dayColumn.formatTime12Hour(eventCreator.startTime) + " - " + dayColumn.formatTime12Hour(eventCreator.endTime)
                        color: Themes.text

                        font {
                            pointSize: Themes.text_base
                        }

                    }

                }

                Column {
                    Layout.fillWidth: true
                    spacing: Themes.m_1

                    CustomText {
                        text: "Title"
                        color: Themes.subtext0

                        font {
                            pointSize: Themes.text_sm
                        }

                    }

                    TextField {
                        id: eventTitleField

                        width: parent.width
                        placeholderText: "Event title"
                        font.family: Themes.defaultFont
                        font.pointSize: Themes.text_base
                        color: Themes.text
                        padding: Themes.p_2

                        background: Rectangle {
                            radius: Themes.rounded_sm
                            border.color: Themes.surface0
                            color: Themes.base
                        }

                    }

                }

                Column {
                    Layout.fillWidth: true
                    spacing: Themes.m_1

                    CustomText {
                        text: "Notes (optional)"
                        color: Themes.subtext0

                        font {
                            pointSize: Themes.text_sm
                        }

                    }

                    TextArea {
                        id: eventNotesField

                        width: parent.width
                        placeholderText: "Add notes..."
                        font.family: Themes.defaultFont
                        font.pointSize: Themes.text_base
                        color: Themes.text
                        padding: Themes.p_2
                        wrapMode: TextArea.Wrap

                        background: Rectangle {
                            radius: Themes.rounded_sm
                            border.color: Themes.surface0
                            color: Themes.base
                        }

                    }

                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Themes.m_2

                    CustomButton {
                        text: "Cancel"
                        Layout.fillWidth: true
                        onClicked: {
                            eventCreator.visible = false;
                            eventCreatorModal.close();
                        }

                        background: Rectangle {
                            color: parent.hovered ? Themes.surface1 : Themes.surface0
                            radius: Themes.rounded_sm
                        }

                    }

                    CustomButton {
                        text: "Create"
                        Layout.fillWidth: true
                        onClicked: {
                            // TODO: Create event
                            console.log("Create event:", eventTitleField.text, eventCreator.startTime, eventCreator.endTime);
                            eventCreator.visible = false;
                            eventCreatorModal.close();
                        }

                        background: Rectangle {
                            color: parent.hovered ? Themes.lavender : Themes.surface0
                            radius: Themes.rounded_sm
                        }

                    }

                }

            }

        }

    }

}
