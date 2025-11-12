import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

ColumnLayout {
    id: yearView

    // Shared date property for navigation
    property var displayedDate: new Date()

    signal monthClicked(int monthIndex, int year)

    spacing: Themes.m_2
    // Force update when displayedDate changes
    onDisplayedDateChanged: {
        // Force update the year container's currentYear
        yearContainer.currentYear = displayedDate.getFullYear();
    }
    // Also update when becoming visible (in case date changed while hidden)
    onVisibleChanged: {
        // Force refresh when view becomes visible

        if (visible)
            yearContainer.currentYear = displayedDate.getFullYear();

    }

    anchors {
        fill: parent
        margins: Themes.m_2
        leftMargin: 0
    }

    // Year header
    RowLayout {
        id: yearHeader

        property int currentYear: yearView.displayedDate.getFullYear()

        function previousYear() {
            var newDate = new Date(yearView.displayedDate);
            newDate.setFullYear(newDate.getFullYear() - 1);
            yearView.displayedDate = newDate;
        }

        function nextYear() {
            var newDate = new Date(yearView.displayedDate);
            newDate.setFullYear(newDate.getFullYear() + 1);
            yearView.displayedDate = newDate;
        }

        Layout.fillWidth: true
        Layout.preferredHeight: Themes.h_12

        // Previous year button
        CustomButton {
            text: "‹"
            Layout.preferredWidth: Themes.w_12
            Layout.preferredHeight: Themes.h_12
            onClicked: yearHeader.previousYear()

            background: Rectangle {
                color: parent.hovered ? Themes.surface1 : Themes.surface0
                radius: Themes.rounded_sm
            }

        }

        CustomText {
            text: yearHeader.currentYear.toString()
            color: Themes.text
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter

            font {
                pointSize: Themes.text_xl
                bold: true
            }

        }

        // Next year button
        CustomButton {
            text: "›"
            Layout.preferredWidth: Themes.w_12
            Layout.preferredHeight: Themes.h_12
            onClicked: yearHeader.nextYear()

            background: Rectangle {
                color: parent.hovered ? Themes.surface1 : Themes.surface0
                radius: Themes.rounded_sm
            }

        }

    }

    // Year grid - 12 months in a 3x4 layout using Column and Row
    ColumnLayout {
        id: yearContainer

        property int currentYear: yearView.displayedDate.getFullYear()

        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: Themes.m_8

        Repeater {
            model: 4

            RowLayout {
                id: monthRow

                property int rowIndex: index

                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: Themes.m_8

                Repeater {
                    model: 3

                    Column {
                        id: monthContainer

                        property int monthIndex: monthRow.rowIndex * 3 + index
                        property int currentMonth: monthIndex
                        property int currentYear: yearContainer.currentYear
                        property var monthDays: getMonthDays(currentMonth, currentYear)

                        function getMonthName(month) {
                            var months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];
                            return months[month];
                        }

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

                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        // Make entire month container clickable
                        MouseArea {
                            anchors.fill: parent
                            onClicked: yearView.monthClicked(monthIndex, yearContainer.currentYear)
                            cursorShape: Qt.PointingHandCursor
                        }

                        // Month name header
                        CustomText {
                            id: monthNameText

                            text: monthContainer.getMonthName(monthIndex)
                            color: Themes.text
                            width: parent.width
                            height: Themes.h_6
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter

                            anchors {
                                top: parent.top
                                left: parent.left
                                right: parent.right
                            }

                            font {
                                pointSize: Themes.text_base
                                bold: true
                            }

                        }

                        // Day names row (mini)
                        Row {
                            width: parent.width
                            height: Themes.h_4
                            spacing: 0

                            anchors {
                                top: monthNameText.bottom
                                topMargin: Themes.m_1
                            }

                            Repeater {
                                model: ["S", "M", "T", "W", "T", "F", "S"]

                                Item {
                                    width: (parent.width / 7)
                                    height: parent.height

                                    CustomText {
                                        text: modelData
                                        color: Themes.subtext0
                                        anchors.centerIn: parent
                                        font.pointSize: Themes.text_xs
                                    }

                                }

                            }

                        }

                        // Mini calendar grid
                        Column {
                            width: parent.width
                            height: parent.height - monthNameText.height - Themes.h_4 - Themes.m_1
                            spacing: 0

                            anchors {
                                top: monthNameText.bottom
                                topMargin: Themes.h_4 + Themes.m_1
                                left: parent.left
                                right: parent.right
                                bottom: parent.bottom
                            }

                            CustomText {
                                id: monthName

                                visible: false
                            }

                            Row {
                                id: dayNames

                                visible: false
                            }

                            Repeater {
                                model: 6

                                Row {
                                    id: weekRow

                                    property int weekIndex: index

                                    width: parent.width
                                    height: parent.height / 6
                                    spacing: 0

                                    Repeater {
                                        model: 7

                                        Item {
                                            property var dayData: monthContainer.monthDays[weekRow.weekIndex * 7 + index]
                                            property int dayIndex: index

                                            width: (parent.width / 7)
                                            height: parent.height

                                            Rectangle {
                                                anchors.fill: parent
                                                color: {
                                                    if (!dayData)
                                                        return "transparent";

                                                    var today = new Date();
                                                    var isToday = dayData.isCurrentMonth && dayData.day === today.getDate() && dayData.month === today.getMonth() && dayData.year === today.getFullYear();
                                                    return isToday ? Qt.rgba(Themes.lavender.r, Themes.lavender.g, Themes.lavender.b, 0.15) : "transparent";
                                                }
                                                border.width: 0
                                            }

                                            CustomText {
                                                text: dayData ? dayData.day : ""
                                                color: {
                                                    if (!dayData)
                                                        return "transparent";

                                                    if (!dayData.isCurrentMonth)
                                                        return Themes.surface2;

                                                    var today = new Date();
                                                    var isToday = dayData.isCurrentMonth && dayData.day === today.getDate() && dayData.month === today.getMonth() && dayData.year === today.getFullYear();
                                                    return isToday ? Themes.lavender : Themes.text;
                                                }
                                                anchors.centerIn: parent

                                                font {
                                                    pointSize: Themes.text_xs
                                                    bold: {
                                                        if (!dayData)
                                                            return false;

                                                        var today = new Date();
                                                        var isToday = dayData.isCurrentMonth && dayData.day === today.getDate() && dayData.month === today.getMonth() && dayData.year === today.getFullYear();
                                                        return isToday;
                                                    }
                                                }

                                                // Today indicator circle
                                                Rectangle {
                                                    anchors.centerIn: parent
                                                    width: Themes.w_4
                                                    height: Themes.h_4
                                                    color: {
                                                        if (!dayData)
                                                            return "transparent";

                                                        var today = new Date();
                                                        var isToday = dayData.isCurrentMonth && dayData.day === today.getDate() && dayData.month === today.getMonth() && dayData.year === today.getFullYear();
                                                        return isToday ? Qt.rgba(Themes.lavender.r, Themes.lavender.g, Themes.lavender.b, 0.3) : "transparent";
                                                    }
                                                    radius: Themes.rounded_full
                                                    z: -1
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

        }

    }

}
