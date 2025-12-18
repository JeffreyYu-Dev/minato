import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

ColumnLayout {
    id: monthView

    property var displayedDate: new Date()
    // Create a unique key to force re-render when date changes
    property string dateKey: displayedDate.getFullYear() + "-" + displayedDate.getMonth() + "-" + displayedDate.getDate()

    signal weekClicked(var date)
    signal yearClicked(int year)

    // Force update when displayedDate changes
    onDisplayedDateChanged: {
        console.log("Month.onDisplayedDateChanged: " + (displayedDate ? displayedDate.getFullYear() + "-" + (displayedDate.getMonth()+1) + "-" + displayedDate.getDate() : "null"));
        // Force recalculation by reassigning the property
        if (monthGrid && displayedDate) {
            var month = displayedDate.getMonth();
            var year = displayedDate.getFullYear();
            console.log("Month: updating to " + year + "-" + (month+1));
            // Update dateKey to force re-render
            dateKey = year + "-" + month + "-" + displayedDate.getDate();
            // Force update by reassigning monthDays
            monthGrid.monthDays = monthGrid.getMonthDays(month, year);
            // Trigger property change notifications
            monthGrid.currentMonth = month;
            monthGrid.currentYear = year;
            monthHeader.currentMonth = month;
            monthHeader.currentYear = year;
        }
    }
    // Also update when becoming visible (in case date changed while hidden)
    onVisibleChanged: {
        if (visible && monthGrid) {
            var month = displayedDate.getMonth();
            var year = displayedDate.getFullYear();
            monthGrid.monthDays = monthGrid.getMonthDays(month, year);
        }
    }
    spacing: 0

    anchors {
        fill: parent
        margins: Themes.m_2
        leftMargin: 0
    }

    // Month header with month name and year
    RowLayout {
        id: monthHeader

        property int currentMonth: {
            // Force recalculation when displayedDate changes
            monthView.displayedDate;
            return monthView.displayedDate ? monthView.displayedDate.getMonth() : 0;
        }
        property int currentYear: {
            // Force recalculation when displayedDate changes
            monthView.displayedDate;
            return monthView.displayedDate ? monthView.displayedDate.getFullYear() : 2024;
        }

        function getMonthName(month) {
            var months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];
            return months[month];
        }


        Layout.fillWidth: true
        Layout.preferredHeight: Themes.h_12

        MouseArea {
            Layout.fillWidth: true
            Layout.preferredHeight: Themes.h_12
            onClicked: monthView.yearClicked(monthHeader.currentYear)
            cursorShape: Qt.PointingHandCursor

            CustomText {
                text: monthHeader.getMonthName(monthHeader.currentMonth) + " " + monthHeader.currentYear
                color: Themes.text
                anchors.centerIn: parent
                horizontalAlignment: Text.AlignHCenter

                font {
                    pointSize: Themes.text_xl
                    bold: true
                }

            }

        }

    }

    // Day names header row
    RowLayout {
        id: dayNamesHeader

        Layout.fillWidth: true
        Layout.preferredHeight: Themes.h_8
        spacing: 0

        Repeater {
            model: ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: Themes.h_8

                Rectangle {
                    width: 1
                    height: parent.height
                    color: Themes.surface0
                    anchors.left: parent.left
                }

                CustomText {
                    text: modelData
                    color: Themes.subtext0

                    anchors {
                        centerIn: parent
                    }

                    font {
                        pointSize: Themes.text_sm
                        bold: true
                    }

                }

            }

        }

    }

    // Month grid
    GridLayout {
        id: monthGrid

        property int currentMonth: {
            // Force recalculation when displayedDate changes
            monthView.displayedDate;
            return monthView.displayedDate ? monthView.displayedDate.getMonth() : 0;
        }
        property int currentYear: {
            // Force recalculation when displayedDate changes
            monthView.displayedDate;
            return monthView.displayedDate ? monthView.displayedDate.getFullYear() : 2024;
        }
        property var monthDays: getMonthDays(currentMonth, currentYear)
        property var dayCells: new Array(42)

        function getMonthDays(month, year) {
            var firstDay = new Date(year, month, 1);
            var lastDay = new Date(year, month + 1, 0);
            var daysInMonth = lastDay.getDate();
            var startDayOfWeek = firstDay.getDay();
            var days = [];
            // Add days from previous month
            var prevMonth = new Date(year, month, 0);
            var daysInPrevMonth = prevMonth.getDate();
            for (var i = startDayOfWeek - 1; i >= 0; i--) {
                days.push({
                    "day": daysInPrevMonth - i,
                    "month": month - 1,
                    "year": year,
                    "isCurrentMonth": false
                });
            }
            // Add days from current month
            for (var j = 1; j <= daysInMonth; j++) {
                days.push({
                    "day": j,
                    "month": month,
                    "year": year,
                    "isCurrentMonth": true
                });
            }
            // Fill remaining days to make 42 total (6 weeks)
            var remainingDays = 42 - days.length;
            for (var k = 1; k <= remainingDays; k++) {
                days.push({
                    "day": k,
                    "month": month + 1,
                    "year": year,
                    "isCurrentMonth": false
                });
            }
            return days;
        }

        // Force recalculation when currentMonth or currentYear changes
        onCurrentMonthChanged: {
            if (monthView.displayedDate) {
                monthDays = getMonthDays(currentMonth, currentYear);
            }
        }
        onCurrentYearChanged: {
            if (monthView.displayedDate) {
                monthDays = getMonthDays(currentMonth, currentYear);
            }
        }
        // Also recalculate when displayedDate changes (in case bindings don't fire)
        Connections {
            target: monthView
            function onDisplayedDateChanged() {
                if (monthView.displayedDate) {
                    var month = monthView.displayedDate.getMonth();
                    var year = monthView.displayedDate.getFullYear();
                    monthDays = getMonthDays(month, year);
                }
            }
        }
        Layout.fillWidth: true
        Layout.fillHeight: true
        columns: 7
        rowSpacing: 0
        columnSpacing: 0

        Repeater {
            model: monthGrid.monthDays

            Item {
                id: dayCellContainer

                Layout.fillWidth: true
                Layout.fillHeight: true

                MouseArea {
                    // CREATE POPOVER (if needed for event creation)
                    // ... you can add popover and dialog code here if event creation is needed ...
                    // Note: If you want to keep event creation, use right-click or add a modifier key check
                    // For now, clicking switches to week view

                    id: dayCell

                    property int dayIndex: index
                    property int dayNumber: modelData.day
                    property int dayMonth: modelData.month
                    property int dayYear: modelData.year
                    property bool isCurrentMonth: modelData.isCurrentMonth
                    property bool isToday: {
                        var today = new Date();
                        return dayNumber === today.getDate() && dayMonth === today.getMonth() && dayYear === today.getFullYear();
                    }
                    property var events: []
                    property var pendingEvents: []
                    property int selectedEventIndex: -1
                    property var selectedEventData: null

                    signal taskCreateRequested(int dayIndex, real startHour, real endHour, string title, string notes)
                    signal taskDeleteRequested(int dayIndex, real startHour, real endHour, string title)

                    function removeEventAt(i) {
                        if (i >= 0 && i < events.length) {
                            var ev = events[i];
                            var newArr = events.slice(0, i).concat(events.slice(i + 1));
                            events = newArr;
                            eventsChanged();
                            taskDeleteRequested(dayIndex, ev.startTime, ev.endTime, ev.title);
                        }
                    }

                    anchors.fill: parent
                    hoverEnabled: true
                    preventStealing: true
                    onClicked: {
                        if (mouse.button === Qt.LeftButton) {
                            // Switch to week view when clicking on a day
                            var clickedDate = new Date(dayYear, dayMonth, dayNumber);
                            monthView.weekClicked(clickedDate);
                        }
                    }
                    Component.onCompleted: {
                        monthGrid.dayCells[dayIndex] = dayCell;
                    }
                    Component.onDestruction: {
                        if (monthGrid.dayCells[dayIndex] === dayCell)
                            monthGrid.dayCells[dayIndex] = null;

                    }

                    // Anchors for popover positioning
                    Item {
                        id: createAnchor

                        width: 1
                        height: 1
                    }

                    Item {
                        id: eventAnchor

                        width: 1
                        height: 1
                    }

                    // Day cell background
                    Rectangle {
                        anchors.fill: parent
                        color: dayCell.isToday ? Qt.rgba(Themes.lavender.r, Themes.lavender.g, Themes.lavender.b, 0.15) : "transparent"
                        border.color: Themes.surface0
                        border.width: 1

                        Rectangle {
                            width: 1
                            height: parent.height
                            color: Themes.surface0
                            anchors.right: parent.right
                        }

                        Rectangle {
                            width: parent.width
                            height: 1
                            color: Themes.surface0
                            anchors.bottom: parent.bottom
                        }

                    }

                    // Day number
                    CustomText {
                        id: dayNumberText

                        text: dayCell.dayNumber
                        color: {
                            if (!dayCell.isCurrentMonth)
                                return Themes.surface2;

                            if (dayCell.isToday)
                                return Themes.lavender;

                            return Themes.text;
                        }

                        anchors {
                            top: parent.top
                            left: parent.left
                            margins: Themes.m_2
                        }

                        font {
                            pointSize: dayCell.isToday ? Themes.text_base : Themes.text_sm
                            bold: dayCell.isToday
                        }

                        // Today indicator circle
                        Rectangle {
                            anchors.centerIn: parent
                            width: Themes.w_6 + Themes.w_1
                            height: Themes.h_6 + Themes.h_1
                            color: dayCell.isToday ? Qt.rgba(Themes.lavender.r, Themes.lavender.g, Themes.lavender.b, 0.3) : "transparent"
                            radius: Themes.rounded_full
                            z: -1
                        }

                    }

                    // Events list
                    Column {
                        spacing: Themes.m_1 / 2

                        anchors {
                            top: dayNumberText.bottom
                            left: parent.left
                            right: parent.right
                            bottom: parent.bottom
                            margins: Themes.m_1
                        }

                        Repeater {
                            model: Math.min(dayCell.events.length, 3)

                            Rectangle {
                                width: parent.width
                                height: Themes.h_4
                                color: Themes.lavender
                                radius: Themes.rounded_xs

                                CustomText {
                                    text: modelData.title || "Untitled"
                                    color: Themes.base
                                    font.pointSize: Themes.text_xs
                                    elide: Text.ElideRight

                                    anchors {
                                        left: parent.left
                                        right: parent.right
                                        verticalCenter: parent.verticalCenter
                                        margins: Themes.m_1
                                    }

                                }

                            }

                        }

                        CustomText {
                            visible: dayCell.events.length > 3
                            text: "+" + (dayCell.events.length - 3) + " more"
                            color: Themes.subtext0

                            anchors {
                                left: parent.left
                                right: parent.right
                            }

                            font {
                                pointSize: Themes.text_xs
                                italic: true
                            }

                        }

                    }

                }

            }

        }

    }

}
