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
                        var tempDate = new Date(currentDate);
                        if (view === "day") {
                            tempDate.setDate(tempDate.getDate() - 1);
                        } else if (view === "week") {
                            tempDate.setDate(tempDate.getDate() - 7);
                        } else if (view === "month") {
                            tempDate.setMonth(tempDate.getMonth() - 1);
                        } else if (view === "year") {
                            tempDate.setFullYear(tempDate.getFullYear() - 1);
                        } else {
                            return; // Unknown view
                        }
                        // Create a completely new Date object with explicit values to trigger QML property change
                        var newDate = new Date(tempDate.getFullYear(), tempDate.getMonth(), tempDate.getDate());
                        if (!isNaN(newDate.getTime())) {
                            customCalendar.displayedDate = newDate;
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
                        var tempDate = new Date(currentDate);
                        if (view === "day") {
                            tempDate.setDate(tempDate.getDate() + 1);
                        } else if (view === "week") {
                            tempDate.setDate(tempDate.getDate() + 7);
                        } else if (view === "month") {
                            tempDate.setMonth(tempDate.getMonth() + 1);
                        } else if (view === "year") {
                            tempDate.setFullYear(tempDate.getFullYear() + 1);
                        } else {
                            return; // Unknown view
                        }
                        // Create a completely new Date object with explicit values to trigger QML property change
                        var newDate = new Date(tempDate.getFullYear(), tempDate.getMonth(), tempDate.getDate());
                        if (!isNaN(newDate.getTime())) {
                            customCalendar.displayedDate = newDate;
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
