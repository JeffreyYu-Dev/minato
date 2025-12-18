import Minato 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import pages 1.0
import themes 1.0

Item {
    id: calendarContainer

    property string currentView: "week" // "week", "month", "year", or "day"
    property var displayedDate: new Date()

    anchors.fill: parent

    // Ensure date is valid when view changes
    onCurrentViewChanged: {
        // Force update all views when switching
        if (displayedDate) {
            var date = new Date(displayedDate);
            displayedDate = new Date(date.getFullYear(), date.getMonth(), date.getDate(), date.getHours(), date.getMinutes(), date.getSeconds());
        }
    }
    
    // Explicitly propagate displayedDate changes to all views
    onDisplayedDateChanged: {
        console.log("CustomCalendar.onDisplayedDateChanged: " + (displayedDate ? displayedDate.getFullYear() + "-" + (displayedDate.getMonth()+1) + "-" + displayedDate.getDate() : "null") + ", view=" + currentView);
        if (displayedDate) {
            // Force update the current view's displayedDate by creating a new Date object
            var newDate = new Date(displayedDate.getTime());
            if (currentView === "day" && dayView) {
                dayView.displayedDate = newDate;
            } else if (currentView === "week" && weekView) {
                weekView.displayedDate = newDate;
            } else if (currentView === "month" && monthView) {
                console.log("CustomCalendar: explicitly updating monthView.displayedDate");
                monthView.displayedDate = newDate;
            } else if (currentView === "year" && yearView) {
                yearView.displayedDate = newDate;
            }
        }
    }

    CalendarController {
        id: sharedCalendarController
    }

    Week {
        id: weekView

        visible: calendarContainer.currentView === "week"
        anchors.fill: parent
        displayedDate: calendarContainer.displayedDate
        calendarController: sharedCalendarController
        onMonthClicked: function(date) {
            calendarContainer.currentView = "month";
            if (date) {
                calendarContainer.displayedDate = date;
                monthView.displayedDate = date;
            } else {
                calendarContainer.displayedDate = weekView.displayedDate;
                monthView.displayedDate = weekView.displayedDate;
            }
        }
        onDayClicked: function(date) {
            calendarContainer.currentView = "day";
            if (date) {
                calendarContainer.displayedDate = date;
                dayView.displayedDate = date;
            } else {
                calendarContainer.displayedDate = weekView.displayedDate;
                dayView.displayedDate = weekView.displayedDate;
            }
        }
    }

    Day {
        id: dayView

        visible: calendarContainer.currentView === "day"
        anchors.fill: parent
        displayedDate: calendarContainer.displayedDate
        calendarController: sharedCalendarController
        onWeekClicked: function(date) {
            calendarContainer.currentView = "week";
            if (date) {
                calendarContainer.displayedDate = date;
                weekView.displayedDate = date;
            } else {
                calendarContainer.displayedDate = dayView.displayedDate;
                weekView.displayedDate = dayView.displayedDate;
            }
        }
        onMonthClicked: function(date) {
            calendarContainer.currentView = "month";
            if (date) {
                calendarContainer.displayedDate = date;
                monthView.displayedDate = date;
            } else {
                calendarContainer.displayedDate = dayView.displayedDate;
                monthView.displayedDate = dayView.displayedDate;
            }
        }
    }

    Month {
        id: monthView

        visible: calendarContainer.currentView === "month"
        anchors.fill: parent
        displayedDate: calendarContainer.displayedDate
        onWeekClicked: function(date) {
            calendarContainer.currentView = "week";
            if (date) {
                calendarContainer.displayedDate = date;
                weekView.displayedDate = date;
            } else {
                calendarContainer.displayedDate = monthView.displayedDate;
                weekView.displayedDate = monthView.displayedDate;
            }
        }
        onYearClicked: function(year) {
            var newDate = new Date(year, 0, 1);
            calendarContainer.displayedDate = newDate;
            yearView.displayedDate = newDate;
            calendarContainer.currentView = "year";
        }
    }

    Year {
        id: yearView

        visible: calendarContainer.currentView === "year"
        anchors.fill: parent
        displayedDate: calendarContainer.displayedDate
        onMonthClicked: function(monthIndex, year) {
            var newDate = new Date(year, monthIndex, 1);
            calendarContainer.displayedDate = newDate;
            monthView.displayedDate = newDate;
            calendarContainer.currentView = "month";
        }
    }

}
