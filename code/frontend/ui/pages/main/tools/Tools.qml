import Minato 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

// TOOLS
Rectangle {
    id: tools
    radius: Themes.rounded_sm
    Layout.alignment: Qt.AlignTop
    Layout.fillWidth: true
    Layout.preferredHeight: Themes.h_12
    color: Themes.base

    property var displayedDate: new Date()
    property string currentView: "week"
    
    signal previousDate()
    signal nextDate()

    function getMonthName(month) {
        var months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];
        return months[month];
    }

    function getDayName(day) {
        var days = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"];
        return days[day];
    }

    function formatDateText() {
        if (!displayedDate)
            return "";
        
        if (currentView === "day") {
            return getDayName(displayedDate.getDay()) + ", " + getMonthName(displayedDate.getMonth()) + " " + displayedDate.getDate() + ", " + displayedDate.getFullYear();
        } else if (currentView === "week") {
            // Show the month and year for week view
            return getMonthName(displayedDate.getMonth()) + " " + displayedDate.getFullYear();
        } else if (currentView === "month") {
            return getMonthName(displayedDate.getMonth()) + " " + displayedDate.getFullYear();
        } else if (currentView === "year") {
            return displayedDate.getFullYear().toString();
        }
        return getMonthName(displayedDate.getMonth()) + " " + displayedDate.getFullYear();
    }

    RowLayout {
        width: parent.width - Themes.m_4
        height: parent.height - Themes.m_4
        anchors.centerIn: parent

        RowLayout {
            // prev/next day - month - year buttons
            Layout.fillHeight: true

            CustomButton {
                Layout.fillHeight: true
                Layout.preferredWidth: height
                text: "<"
                font.bold: true
                onClicked: {
                    tools.previousDate();
                }
            }

            CustomButton {
                Layout.fillHeight: true
                Layout.preferredWidth: height
                text: ">"
                font.bold: true
                onClicked: {
                    tools.nextDate();
                }
            }

            CustomText {
                text: tools.formatDateText()
            }

        }

    }

}
