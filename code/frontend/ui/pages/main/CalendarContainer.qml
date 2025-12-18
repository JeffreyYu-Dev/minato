import Minato 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

RowLayout {
    id: calendarContainer

    property bool openRightSideBar: false

    spacing: 0

    CalendarController {
        id: calendarController
    }

    SidebarContainer {
        Layout.preferredWidth: 200
        Layout.fillHeight: true
    }

    RowLayout {
        Layout.margins: Themes.m_2
        Layout.leftMargin: Themes.m_0
        Layout.preferredHeight: parent.height
        Layout.preferredWidth: parent.width

        ColumnLayout {
            Layout.preferredHeight: parent.height
            Layout.preferredWidth: parent.width

            // TOOLS
            Tools {
                id: toolsComponent
                displayedDate: customCalendar.displayedDate
                currentView: customCalendar.currentView
                onPreviousDate: function() {
                    // Use the Tools component's bound currentView property, which is always synchronized
                    var view = toolsComponent.currentView;
                    var currentDate = customCalendar.displayedDate;
                    if (!currentDate) return;
                    if (!view || view === "") {
                        // Fallback to calendar's currentView if Tools property is not set
                        view = customCalendar.currentView;
                    }
                    if (!view || view === "") return;
                    
                    try {
                        var year = currentDate.getFullYear();
                        var month = currentDate.getMonth();
                        var day = currentDate.getDate();
                        
                        console.log("PreviousDate: view=" + view + ", current=" + year + "-" + (month+1) + "-" + day);
                        
                        if (view === "day") {
                            // Use Date object to handle month/year rollover automatically
                            var tempDate = new Date(year, month, day - 1);
                            year = tempDate.getFullYear();
                            month = tempDate.getMonth();
                            day = tempDate.getDate();
                        } else if (view === "week") {
                            // For week view, we need to move by 7 days
                            // Use Date object to handle month/year rollover automatically
                            var tempDate = new Date(year, month, day - 7);
                            year = tempDate.getFullYear();
                            month = tempDate.getMonth();
                            day = tempDate.getDate();
                        } else if (view === "month") {
                            month = month - 1;
                            if (month < 0) {
                                month = 11;
                                year = year - 1;
                            }
                            // Clamp day to valid days in the target month
                            var lastDayOfMonth = new Date(year, month + 1, 0).getDate();
                            day = Math.min(day, lastDayOfMonth);
                        } else if (view === "year") {
                            year = year - 1;
                            // Handle leap year edge case (Feb 29)
                            if (month === 1 && day === 29) {
                                var isLeapYear = (year % 4 === 0 && year % 100 !== 0) || (year % 400 === 0);
                                if (!isLeapYear) {
                                    day = 28;
                                }
                            }
                        } else {
                            return; // Unknown view
                        }
                        console.log("PreviousDate: new=" + year + "-" + (month+1) + "-" + day);
                        
                        // Create a completely new Date object with explicit values to trigger QML property change
                        var newDate = new Date(year, month, day);
                        if (!isNaN(newDate.getTime())) {
                            // Update the main displayedDate - create a new Date object to ensure QML detects the change
                            customCalendar.displayedDate = new Date(newDate.getTime());
                            console.log("PreviousDate: updated displayedDate to " + newDate);
                        }
                    } catch (e) {
                        console.log("Error updating date:", e);
                    }
                }
                onNextDate: function() {
                    // Use the Tools component's bound currentView property, which is always synchronized
                    var view = toolsComponent.currentView;
                    var currentDate = customCalendar.displayedDate;
                    if (!currentDate) return;
                    if (!view || view === "") {
                        // Fallback to calendar's currentView if Tools property is not set
                        view = customCalendar.currentView;
                    }
                    if (!view || view === "") return;
                    
                    try {
                        var year = currentDate.getFullYear();
                        var month = currentDate.getMonth();
                        var day = currentDate.getDate();
                        
                        console.log("NextDate: view=" + view + ", current=" + year + "-" + month + "-" + day);
                        
                        if (view === "day") {
                            // Use Date object to handle month/year rollover automatically
                            var tempDate = new Date(year, month, day + 1);
                            year = tempDate.getFullYear();
                            month = tempDate.getMonth();
                            day = tempDate.getDate();
                        } else if (view === "week") {
                            // For week view, we need to move by 7 days
                            // Use Date object to handle month/year rollover automatically
                            var tempDate = new Date(year, month, day + 7);
                            year = tempDate.getFullYear();
                            month = tempDate.getMonth();
                            day = tempDate.getDate();
                        } else if (view === "month") {
                            month = month + 1;
                            if (month > 11) {
                                month = 0;
                                year = year + 1;
                            }
                            // Clamp day to valid days in the target month
                            var lastDayOfMonth = new Date(year, month + 1, 0).getDate();
                            day = Math.min(day, lastDayOfMonth);
                        } else if (view === "year") {
                            year = year + 1;
                            // Handle leap year edge case (Feb 29)
                            if (month === 1 && day === 29) {
                                var isLeapYear = (year % 4 === 0 && year % 100 !== 0) || (year % 400 === 0);
                                if (!isLeapYear) {
                                    day = 28;
                                }
                            }
                        } else {
                            return; // Unknown view
                        }
                        
                        console.log("NextDate: new=" + year + "-" + (month+1) + "-" + day);
                        
                        // Create a completely new Date object with explicit values to trigger QML property change
                        var newDate = new Date(year, month, day);
                        if (!isNaN(newDate.getTime())) {
                            // Update the main displayedDate - this should propagate via bindings
                            // Use a temporary different date first to force QML to detect the change
                            customCalendar.displayedDate = new Date(1970, 0, 1);
                            Qt.callLater(function() {
                                customCalendar.displayedDate = newDate;
                            });
                            console.log("NextDate: updated displayedDate to " + newDate);
                        }
                    } catch (e) {
                        console.log("Error updating date:", e);
                    }
                }
            }

            // CALENDAR
            Rectangle {
                radius: Themes.rounded_sm
                Layout.fillHeight: true
                Layout.fillWidth: true
                color: Themes.base

                CustomCalendar {
                    id: customCalendar
                }

            }

        }

    }

    // right sidebar
    DataSidebar {
        Layout.margins: Themes.m_2
        Layout.leftMargin: Themes.m_0
        sidebarWidth: calendarContainer.openRightSideBar ? Math.max(app.width / 7, 200) : 0
        visible: Layout.preferredWidth > 0

        Behavior on Layout.preferredWidth {
            NumberAnimation {
                duration: Themes.duration_75
                easing.type: Easing.InOutQuad
            }

        }

    }

}
