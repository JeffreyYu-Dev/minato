import Minato 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

Rectangle {
    // TODO: change events tab to a book icon maybe?

    property int sidebarWidth: 200
    property int selectedTab: 0
    property var tabs: [{
        "title": "Events/Tasks",
        "icon": {
            "src": "qrc:assets/icons/calendar",
            "colour": Themes.lavender
        },
        "component": upcoming
    }, {
        "title": "Conflicts",
        "icon": {
            "src": "qrc:assets/icons/blend",
            "colour": Themes.maroon
        },
        "component": conflicts
    }, {
        "title": "FUTURE FEATURE",
        "icon": {
            "src": "qrc:assets/icons/blend",
            "colour": Themes.green
        },
        "component": aiScheduler
    }]

    Layout.fillHeight: true
    Layout.preferredWidth: sidebarWidth

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        Rectangle {
            clip: true // Add this line
            Layout.alignment: Qt.AlignTop
            Layout.fillWidth: true
            Layout.preferredHeight: Themes.h_8
            color: Themes.surface0
            topRightRadius: Themes.rounded
            topLeftRadius: Themes.rounded

            // tabs
            RowLayout {
                id: tabRow

                spacing: 0
                anchors.fill: parent

                Repeater {
                    model: tabs

                    Button {
                        property bool isSelected: selectedTab === index

                        Layout.fillWidth: true
                        Layout.preferredHeight: parent.height
                        onClicked: {
                            selectedTab = index;
                        }

                        HoverHandler {
                            cursorShape: Qt.PointingHandCursor
                        }

                        icon {
                            name: modelData.title
                            source: modelData.icon.src
                            color: isSelected ? modelData.icon.colour : Themes.text
                        }

                        background: Rectangle {
                            color: isSelected ? Themes.base : "transparent"
                            topRightRadius: index === tabs.length - 1 ? Themes.rounded : 0
                            topLeftRadius: index === 0 ? Themes.rounded : 0
                        }

                    }

                }

            }

        }

        Rectangle {
            // content
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: Themes.base
            bottomRightRadius: Themes.rounded
            bottomLeftRadius: Themes.rounded

            Item {
                anchors.fill: parent
                anchors.margins: Themes.m_2

                Loader {
                    id: dataSidebarLoader

                    width: parent.width
                    height: parent.height
                    sourceComponent: tabs[selectedTab].component
                }

            }

            Component {
                id: upcoming

                ColumnLayout {
                    id: upcomingComponent

                    property var todayEvents: []

                    function getTodayEvents() {
                        var result = [];
                        var today = new Date();
                        var formattedTargetDate = Qt.formatDate(today, "yyyy-MM-dd");
                        var totalEvents = calendarController.eventCount();
                        for (var i = 0; i < totalEvents; i++) {
                            var evt = calendarController.eventAt(i);
                            if (!evt)
                                continue;

                            var hasTimestampOnDate = false;
                            // Check main date (backward compatibility)
                            var evtDate = evt.date;
                            if (evtDate) {
                                var formattedEventDate = Qt.formatDate(evtDate, "yyyy-MM-dd");
                                if (formattedEventDate === formattedTargetDate)
                                    hasTimestampOnDate = true;

                            }
                            // Check all timestamps
                            if (evt.timestampsAsVariantList) {
                                var timestamps = evt.timestampsAsVariantList();
                                for (var j = 0; j < timestamps.length; j++) {
                                    var ts = timestamps[j];
                                    if (!ts)
                                        continue;

                                    var tsDate = null;
                                    if (ts.startDateMs !== undefined) {
                                        tsDate = new Date(ts.startDateMs);
                                    } else if (ts.startDateStr) {
                                        tsDate = new Date(ts.startDateStr);
                                    } else if (ts.startDate) {
                                        var qdt = ts.startDate;
                                        if (qdt && typeof qdt.getTime === 'function')
                                            tsDate = qdt;
                                        else if (qdt && typeof qdt.toMSecsSinceEpoch === 'function')
                                            tsDate = new Date(qdt.toMSecsSinceEpoch());
                                        else if (typeof qdt === 'string')
                                            tsDate = new Date(qdt);
                                    }
                                    if (tsDate && tsDate.getTime) {
                                        var formattedTsDate = Qt.formatDate(tsDate, "yyyy-MM-dd");
                                        if (formattedTsDate === formattedTargetDate) {
                                            hasTimestampOnDate = true;
                                            break;
                                        }
                                    }
                                }
                            }
                            if (hasTimestampOnDate)
                                result.push(evt);

                        }
                        // Sort events by start time
                        result.sort(function(a, b) {
                            var aTime = getEventStartTime(a);
                            var bTime = getEventStartTime(b);
                            return aTime - bTime;
                        });
                        return result;
                    }

                    function getEventStartTime(event) {
                        // Try to get start time from timestamps first
                        if (event.timestampsAsVariantList) {
                            var timestamps = event.timestampsAsVariantList();
                            var today = new Date();
                            var formattedTargetDate = Qt.formatDate(today, "yyyy-MM-dd");
                            for (var i = 0; i < timestamps.length; i++) {
                                var ts = timestamps[i];
                                if (!ts)
                                    continue;

                                var tsDate = null;
                                if (ts.startDateMs !== undefined)
                                    tsDate = new Date(ts.startDateMs);
                                else if (ts.startDateStr)
                                    tsDate = new Date(ts.startDateStr);
                                if (tsDate && tsDate.getTime) {
                                    var formattedTsDate = Qt.formatDate(tsDate, "yyyy-MM-dd");
                                    if (formattedTsDate === formattedTargetDate) {
                                        var hours = tsDate.getHours();
                                        var minutes = tsDate.getMinutes();
                                        return hours * 60 + minutes; // Return minutes since midnight
                                    }
                                }
                            }
                        }
                        // Fallback to event's startHour
                        return event.startHour * 60;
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

                    function formatEventTime(event) {
                        // Try to get time from timestamps first
                        if (event.timestampsAsVariantList) {
                            var timestamps = event.timestampsAsVariantList();
                            var today = new Date();
                            var formattedTargetDate = Qt.formatDate(today, "yyyy-MM-dd");
                            for (var i = 0; i < timestamps.length; i++) {
                                var ts = timestamps[i];
                                if (!ts)
                                    continue;

                                var startDate = null;
                                var endDate = null;
                                if (ts.startDateMs !== undefined)
                                    startDate = new Date(ts.startDateMs);
                                else if (ts.startDateStr)
                                    startDate = new Date(ts.startDateStr);
                                if (ts.endDateMs !== undefined)
                                    endDate = new Date(ts.endDateMs);
                                else if (ts.endDateStr)
                                    endDate = new Date(ts.endDateStr);
                                if (startDate && startDate.getTime) {
                                    var formattedTsDate = Qt.formatDate(startDate, "yyyy-MM-dd");
                                    if (formattedTsDate === formattedTargetDate) {
                                        var startHour = startDate.getHours() + startDate.getMinutes() / 60;
                                        if (endDate && endDate.getTime) {
                                            var endHour = endDate.getHours() + endDate.getMinutes() / 60;
                                            return formatTime12Hour(startHour) + " - " + formatTime12Hour(endHour);
                                        } else {
                                            return formatTime12Hour(startHour);
                                        }
                                    }
                                }
                            }
                        }
                        // Fallback to event's startHour/endHour
                        var startHour = event.startHour || 0;
                        var endHour = event.endHour || 0;
                        if (endHour > startHour)
                            return formatTime12Hour(startHour) + " - " + formatTime12Hour(endHour);
                        else
                            return formatTime12Hour(startHour);
                    }

                    anchors.fill: parent
                    spacing: Themes.m_2
                    Component.onCompleted: {
                        todayEvents = getTodayEvents();
                    }

                    CalendarController {
                        id: calendarController
                    }

                    Connections {
                        function onEventsChanged() {
                            todayEvents = getTodayEvents();
                        }

                        target: calendarController
                    }

                    CustomText {
                        Layout.fillWidth: true
                        text: "Today's Events"
                        font.pointSize: Themes.text_lg
                        font.weight: Themes.font_bold
                    }

                    ScrollView {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true

                        Column {
                            width: parent.width
                            spacing: Themes.m_2

                            CustomText {
                                visible: (upcomingComponent.todayEvents || []).length === 0
                                width: parent.width
                                text: "No events for today"
                                color: Themes.subtext0
                                font.pointSize: Themes.text_base
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }

                            Repeater {
                                model: upcomingComponent.todayEvents || []

                                Rectangle {
                                    width: parent.width
                                    height: Themes.h_16
                                    color: Themes.surface0
                                    radius: Themes.rounded_sm

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.margins: Themes.p_2
                                        spacing: Themes.m_2

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            Layout.fillHeight: true
                                            spacing: Themes.m_0_5

                                            CustomText {
                                                Layout.fillWidth: true
                                                text: modelData.title || "Untitled Event"
                                                font.pointSize: Themes.text_base
                                                font.weight: Themes.font_bold
                                                elide: Text.ElideRight
                                            }

                                            CustomText {
                                                Layout.fillWidth: true
                                                text: upcomingComponent.formatEventTime(modelData)
                                                font.pointSize: Themes.text_sm
                                                color: Themes.lavender
                                                elide: Text.ElideRight
                                            }

                                        }

                                    }

                                }

                            }

                        }

                    }

                }

            }

            Component {
                id: conflicts

                ColumnLayout {
                    id: conflictsComponent

                    property var conflictList: conflictsCalendarController.getConflicts()

                    function formatEventTime(event) {
                        // Try to get time from timestamps first
                        if (event.timestampsAsVariantList) {
                            var timestamps = event.timestampsAsVariantList();
                            if (timestamps.length > 0) {
                                var ts = timestamps[0];
                                var startDate = null;
                                var endDate = null;
                                if (ts.startDateMs !== undefined)
                                    startDate = new Date(ts.startDateMs);
                                else if (ts.startDateStr)
                                    startDate = new Date(ts.startDateStr);
                                if (ts.endDateMs !== undefined)
                                    endDate = new Date(ts.endDateMs);
                                else if (ts.endDateStr)
                                    endDate = new Date(ts.endDateStr);
                                if (startDate && startDate.getTime) {
                                    var startHour = startDate.getHours() + startDate.getMinutes() / 60;
                                    if (endDate && endDate.getTime) {
                                        var endHour = endDate.getHours() + endDate.getMinutes() / 60;
                                        return formatTime12Hour(startHour) + " - " + formatTime12Hour(endHour);
                                    } else {
                                        return formatTime12Hour(startHour);
                                    }
                                }
                            }
                        }
                        // Fallback to event's startHour/endHour
                        var startHour = event.startHour || 0;
                        var endHour = event.endHour || 0;
                        if (endHour > startHour)
                            return formatTime12Hour(startHour) + " - " + formatTime12Hour(endHour);
                        else
                            return formatTime12Hour(startHour);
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

                    function getDayName(day) {
                        var days = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"];
                        return days[day];
                    }

                    function getMonthName(month) {
                        var months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];
                        return months[month];
                    }

                    function getEventDate(event) {
                        // Try to get date from timestamps first
                        if (event.timestampsAsVariantList) {
                            var timestamps = event.timestampsAsVariantList();
                            if (timestamps.length > 0) {
                                var ts = timestamps[0];
                                var startDate = null;
                                if (ts.startDateMs !== undefined)
                                    startDate = new Date(ts.startDateMs);
                                else if (ts.startDateStr)
                                    startDate = new Date(ts.startDateStr);
                                if (startDate && startDate.getTime)
                                    return startDate;

                            }
                        }
                        // Fallback to event's date property
                        var eventDate = event.date;
                        if (eventDate)
                            return new Date(eventDate.getFullYear(), eventDate.getMonth(), eventDate.getDate());

                        return null;
                    }

                    function formatEventDate(event) {
                        var date = getEventDate(event);
                        if (!date)
                            return "";

                        var dayName = getDayName(date.getDay());
                        var monthName = getMonthName(date.getMonth());
                        var day = date.getDate();
                        var year = date.getFullYear();
                        return dayName + ", " + monthName + " " + day + ", " + year;
                    }

                    anchors.fill: parent
                    spacing: Themes.m_2
                    Component.onCompleted: {
                        conflictList = conflictsCalendarController.getConflicts();
                    }

                    CalendarController {
                        id: conflictsCalendarController
                    }

                    Connections {
                        function onEventsChanged() {
                            conflictList = conflictsCalendarController.getConflicts();
                        }

                        target: conflictsCalendarController
                    }

                    CustomText {
                        Layout.fillWidth: true
                        text: "Conflicts"
                        font.pointSize: Themes.text_lg
                        font.weight: Themes.font_bold
                    }

                    ScrollView {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true

                        Column {
                            width: parent.width
                            spacing: Themes.m_2

                            CustomText {
                                visible: (conflictsComponent.conflictList || []).length === 0
                                width: parent.width
                                text: "No conflicts"
                                color: Themes.subtext0
                                font.pointSize: Themes.text_base
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }

                            Repeater {
                                model: conflictsComponent.conflictList || []

                                Rectangle {
                                    width: parent.width
                                    height: conflictColumn.implicitHeight + Themes.p_3
                                    color: Themes.surface0
                                    radius: Themes.rounded_sm

                                    Column {
                                        id: conflictColumn

                                        width: parent.width - Themes.p_3
                                        anchors.left: parent.left
                                        anchors.top: parent.top
                                        anchors.margins: Themes.p_2
                                        spacing: Themes.m_2

                                        CustomText {
                                            width: parent.width
                                            text: "Conflict"
                                            font.pointSize: Themes.text_sm
                                            font.weight: Themes.font_bold
                                            color: Themes.maroon
                                        }

                                        // Event 1
                                        Rectangle {
                                            width: parent.width
                                            height: event1Column.implicitHeight + Themes.p_2
                                            color: Themes.mantle
                                            radius: Themes.rounded_sm

                                            Column {
                                                id: event1Column

                                                width: parent.width - Themes.p_2
                                                anchors.left: parent.left
                                                anchors.top: parent.top
                                                anchors.margins: Themes.p_1
                                                spacing: Themes.m_0_5

                                                CustomText {
                                                    width: parent.width
                                                    text: modelData.event1 ? (modelData.event1.title || "Untitled Event") : ""
                                                    font.pointSize: Themes.text_base
                                                    font.weight: Themes.font_bold
                                                    elide: Text.ElideRight
                                                }

                                                CustomText {
                                                    width: parent.width
                                                    text: modelData.event1 ? conflictsComponent.formatEventDate(modelData.event1) : ""
                                                    font.pointSize: Themes.text_xs
                                                    color: Themes.subtext0
                                                    elide: Text.ElideRight
                                                }

                                                CustomText {
                                                    width: parent.width
                                                    text: modelData.event1 ? conflictsComponent.formatEventTime(modelData.event1) : ""
                                                    font.pointSize: Themes.text_sm
                                                    color: Themes.lavender
                                                    elide: Text.ElideRight
                                                }

                                            }

                                        }

                                        // Event 2
                                        Rectangle {
                                            width: parent.width
                                            height: event2Column.implicitHeight + Themes.p_2
                                            color: Themes.mantle
                                            radius: Themes.rounded_sm

                                            Column {
                                                id: event2Column

                                                width: parent.width - Themes.p_2
                                                anchors.left: parent.left
                                                anchors.top: parent.top
                                                anchors.margins: Themes.p_1
                                                spacing: Themes.m_0_5

                                                CustomText {
                                                    width: parent.width
                                                    text: modelData.event2 ? (modelData.event2.title || "Untitled Event") : ""
                                                    font.pointSize: Themes.text_base
                                                    font.weight: Themes.font_bold
                                                    elide: Text.ElideRight
                                                }

                                                CustomText {
                                                    width: parent.width
                                                    text: modelData.event2 ? conflictsComponent.formatEventDate(modelData.event2) : ""
                                                    font.pointSize: Themes.text_xs
                                                    color: Themes.subtext0
                                                    elide: Text.ElideRight
                                                }

                                                CustomText {
                                                    width: parent.width
                                                    text: modelData.event2 ? conflictsComponent.formatEventTime(modelData.event2) : ""
                                                    font.pointSize: Themes.text_sm
                                                    color: Themes.lavender
                                                    elide: Text.ElideRight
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

            Component {
                id: aiScheduler

                CustomText {
                    text: "UPCOMING FEATURE"
                }

            }

        }

    }

}
