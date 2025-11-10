import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

ColumnLayout {
    id: week

    property var displayedDate: new Date()

    signal monthClicked(var date)
    signal dayClicked(var date)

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

        function previousWeek() {
            var newDate = new Date(week.displayedDate);
            newDate.setDate(newDate.getDate() - 7);
            week.displayedDate = newDate;
        }

        function nextWeek() {
            var newDate = new Date(week.displayedDate);
            newDate.setDate(newDate.getDate() + 7);
            week.displayedDate = newDate;
        }

        Layout.fillWidth: true
        spacing: 0

        // Spacer to align with hour labels column below
        Item {
            Layout.preferredWidth: Themes.w_12
            Layout.fillHeight: true
        }

        // Centered month navigation
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: Themes.h_12
            Layout.alignment: Qt.AlignHCenter

            CustomButton {
                text: "‹"
                Layout.preferredWidth: Themes.w_12
                Layout.preferredHeight: Themes.h_12
                onClicked: header.previousWeek()

                background: Rectangle {
                    color: parent.hovered ? Themes.surface1 : Themes.surface0
                    radius: Themes.rounded_sm
                }

            }

            MouseArea {
                Layout.fillWidth: true
                Layout.preferredHeight: Themes.h_12
                onClicked: {
                    week.monthClicked(weekDayHeader.currentDate);
                }
                cursorShape: Qt.PointingHandCursor

                CustomText {
                    text: header.getMonth(weekDayHeader.currentDate.getMonth()) + " " + weekDayHeader.currentDate.getFullYear()
                    color: Themes.lavender
                    anchors.centerIn: parent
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

            CustomButton {
                text: "›"
                Layout.preferredWidth: Themes.w_12
                Layout.preferredHeight: Themes.h_12
                onClicked: header.nextWeek()

                background: Rectangle {
                    color: parent.hovered ? Themes.surface1 : Themes.surface0
                    radius: Themes.rounded_sm
                }

            }

        }

        // Spacer to align with next button area (or remove if not needed)
        Item {
            Layout.preferredWidth: Themes.w_12
            Layout.fillHeight: true
        }

    }

    // Weekday header row - directly above day columns
    Row {
        id: weekDayHeader

        property var currentDate: week.displayedDate
        property var weekDayNumbers: getWeekDayNumbers(currentDate)
        property var weekDates: getWeekDates(currentDate)
        // Get today's date for comparison
        property var today: new Date()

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

        function getWeekDates(date) {
            var weekStart = getWeekStart(date);
            var dates = [];
            for (var i = 0; i < 7; i++) {
                var d = new Date(weekStart);
                d.setDate(weekStart.getDate() + i);
                dates.push(d);
            }
            return dates;
        }

        Layout.fillWidth: true
        Layout.preferredHeight: implicitHeight
        spacing: 0

        // Spacer to align with hour labels column
        Item {
            width: Themes.w_12
            height: parent.height
        }

        Repeater {
            model: 7

            Item {
                property var dayDate: weekDayHeader.weekDates[index]
                property bool isToday: {
                    var today = weekDayHeader.today;
                    return dayDate.getDate() === today.getDate() && dayDate.getMonth() === today.getMonth() && dayDate.getFullYear() === today.getFullYear();
                }

                width: (parent.width - Themes.w_12) / 7
                height: day.implicitHeight + Themes.h_2

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        week.dayClicked(dayDate);
                    }
                    cursorShape: Qt.PointingHandCursor
                }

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
                    anchors.horizontalCenter: parent.horizontalCenter

                    CustomText {
                        width: parent.width
                        text: ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"][index]
                        horizontalAlignment: Text.AlignHCenter
                        color: isToday ? Themes.lavender : Themes.subtext0

                        font {
                            pointSize: Themes.text_sm
                        }

                    }

                    CustomText {
                        width: parent.width
                        text: {
                            var dayNum = weekDayHeader.weekDayNumbers[index];
                            // Show month name when it's the 1st of a month
                            if (dayNum === 1)
                                return header.getMonth(dayDate.getMonth()) + " " + dayNum;

                            return dayNum;
                        }
                        horizontalAlignment: Text.AlignHCenter
                        color: isToday ? Themes.lavender : Themes.subtext0

                        font {
                            bold: true
                        }

                        Rectangle {
                            anchors.centerIn: parent
                            width: Themes.w_6 + Themes.w_1
                            height: Themes.h_6 + Themes.h_1
                            color: isToday ? Qt.rgba(Themes.lavender.r, Themes.lavender.g, Themes.lavender.b, 0.3) : "transparent"
                            radius: Themes.rounded_full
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

                Row {
                    id: dayColumnsRow

                    property real dayWidth: (parent.width - Themes.w_12) / 7

                    Layout.fillHeight: true
                    Layout.fillWidth: true
                    spacing: 0

                    Repeater {
                        model: 7

                        MouseArea {
                            id: dayColumn

                            property int dayIndex: index
                            property var events: []
                            property var dayDate: weekDayHeader.weekDates[index]
                            property bool isToday: {
                                var today = new Date();
                                return dayDate.getDate() === today.getDate() && dayDate.getMonth() === today.getMonth() && dayDate.getFullYear() === today.getFullYear();
                            }
                            // Check if event should be visible for this day
                            property bool shouldShowEvent: {
                                // Only show events for today in the current week
                                return isToday;
                            }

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

                            width: dayColumnsRow.dayWidth
                            height: parent.height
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
                                            visible: dayIndex == 0
                                            anchors.right: parent.left
                                        }

                                    }

                                }

                            }

                            Rectangle {
                                id: eventCreator

                                property real startTime: 0
                                property real endTime: 0

                                width: parent.width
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

                                Modal {
                                    id: eventCreatorModal

                                    onClosed: {
                                    }

                                    RowLayout {
                                        anchors.fill: parent
                                        spacing: Themes.m_4

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: Themes.m_2

                                            // task naming
                                            Column {
                                                Layout.fillWidth: true
                                                spacing: Themes.m_2

                                                Label {
                                                    width: parent.width
                                                    text: qsTr("Task/Event")
                                                    font.family: Themes.defaultFont
                                                    font.pointSize: Themes.text_base
                                                    color: Themes.text
                                                    font.weight: Themes.font_bold
                                                }

                                                TextField {
                                                    width: parent.width
                                                    placeholderText: qsTr("Assignment 1")
                                                    font.family: Themes.defaultFont
                                                    font.pointSize: Themes.text_base
                                                    color: Themes.lavender
                                                    padding: Themes.p_2
                                                    placeholderTextColor: Themes.subtext0
                                                    onTextEdited: (text) => {
                                                    }

                                                    background: Rectangle {
                                                        radius: Themes.rounded_sm
                                                        border.color: Themes.surface0
                                                        color: "transparent"
                                                    }

                                                }

                                            }

                                            // description
                                            TextArea {
                                                wrapMode: Text.WordWrap
                                                Layout.fillWidth: true
                                                Layout.fillHeight: true
                                                placeholderText: qsTr("Notes(optional)")
                                                font.family: Themes.defaultFont
                                                font.pointSize: Themes.text_base
                                                color: Themes.lavender
                                                padding: Themes.p_2
                                                placeholderTextColor: Themes.subtext0
                                                onTextEdited: (text) => {
                                                }

                                                background: Rectangle {
                                                    radius: Themes.rounded_sm
                                                    border.color: Themes.surface0
                                                    color: "transparent"
                                                }

                                            }

                                            RowLayout {
                                                Item {
                                                    Layout.fillWidth: true
                                                }

                                                CustomButton {
                                                    text: "Save"
                                                }

                                            }

                                        }

                                        ColumnLayout {
                                            Rectangle {
                                                Layout.preferredWidth: 150
                                                Layout.preferredHeight: 200
                                                color: "transparent"
                                                radius: Themes.rounded_sm

                                                border {
                                                    width: 1
                                                    color: Themes.surface0
                                                }

                                                ListView {
                                                    anchors.fill: parent

                                                    model: ListModel {
                                                        ListElement {
                                                            name: "hi"
                                                        }

                                                    }

                                                    delegate: Rectangle {
                                                        required property string name

                                                        width: parent.width

                                                        RowLayout {
                                                            width: parent.width

                                                            CustomText {
                                                                text: name
                                                            }

                                                            Item {
                                                                Layout.fillWidth: true
                                                            }

                                                            CustomText {
                                                                text: "trash"
                                                            }

                                                        }

                                                    }

                                                }

                                            }

                                            CustomButton {
                                                Layout.fillWidth: true
                                                text: "+"
                                            }

                                        }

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
                                property real hourHeight: Math.max(Themes.h_12, scrollView.height / 24)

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
