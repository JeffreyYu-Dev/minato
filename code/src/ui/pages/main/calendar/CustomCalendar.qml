import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import pages 1.0
import themes 1.0

Item {
    id: calendarContainer

    property string currentView: "week" // "week", "month", or "year"
    property var displayedDate: new Date()

    anchors.fill: parent

    Week {
        id: weekView

        visible: calendarContainer.currentView === "week"
        anchors.fill: parent
        displayedDate: calendarContainer.displayedDate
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
            // Create a completely new Date object and assign it
            var newDate = new Date(year, monthIndex, 1);
            // Force a new date by creating a new object
            calendarContainer.displayedDate = newDate;
            // Force update the month view's displayedDate immediately
            monthView.displayedDate = newDate;
            // Switch view after a small delay to ensure date is processed
            calendarContainer.currentView = "month";
        }
    }

}
