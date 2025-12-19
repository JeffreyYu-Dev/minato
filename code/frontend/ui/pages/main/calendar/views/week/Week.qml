import Minato 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

ColumnLayout {
    id: week

    property var displayedDate: new Date()
    property var sidebarCalendars: AppState.sidebarCalendars
    property var calendarCategories: {
        var calendars = sidebarCalendars || [];
        if (!calendars || calendars.length === 0)
            return [];

        var selected = AppState.selectedCalendar;
        var fallbackCategories = calendars[0] && calendars[0].categories ? calendars[0].categories : [];
        if (!selected || selected === "")
            return fallbackCategories;

        for (var i = 0; i < calendars.length; i++) {
            var calendar = calendars[i];
            if (!calendar)
                continue;

            var calendarId = calendarIdentifier(calendar);
            if (calendarId === selected || calendar.title === selected)
                return calendar.categories || [];

        }
        return fallbackCategories;
    }
    property var enabledCategories: {
        var categories = calendarCategories || [];
        var enabledList = [];
        for (var i = 0; i < categories.length; i++) {
            var category = categories[i];
            if (!category)
                continue;

            if (category.enabled === undefined || category.enabled === null)
                enabledList.push(category);
            else if (category.enabled)
                enabledList.push(category);
        }
        return enabledList;
    }
    property CalendarController calendarController: _calendarController
    property int selectedEventIndex: -1  // Track the currently selected event index to highlight all its timestamps
    property var selectedEvent: null  // Track the currently selected event object
    
    function isEventSelected(event) {
        if (!event || selectedEventIndex < 0) return false;
        var eventIndex = calendarController.indexOfEvent(event);
        return eventIndex === selectedEventIndex && eventIndex >= 0;
    }

    signal monthClicked(var date)
    signal dayClicked(var date)

    function calendarIdentifier(calendar) {
        if (!calendar)
            return "";

        if (calendar.id !== undefined && calendar.id !== null && calendar.id !== "")
            return calendar.id;

        return calendar.title || "";
    }

    function categoryIdentifier(category) {
        if (!category)
            return "";

        if (category.id !== undefined && category.id !== null && category.id !== "")
            return category.id;

        return category.title || "";
    }

    function findCategory(categoryId) {
        if (!categoryId)
            return null;

        var categories = calendarCategories || [];
        for (var i = 0; i < categories.length; i++) {
            var category = categories[i];
            if (!category)
                continue;

            var identifier = categoryIdentifier(category);
            if (identifier === categoryId || category.title === categoryId)
                return category;

        }
        return null;
    }

    function getCategoryById(categoryId) {
        return findCategory(categoryId);
    }

    function getCategoryByIndex(index) {
        var categories = calendarCategories || [];
        if (!categories || index < 0 || index >= categories.length)
            return null;

        return categories[index];
    }

    function isCategoryInList(categoryId) {
        if (!categoryId)
            return false;

        return findCategory(categoryId) !== null;
    }

    function indexForCategoryId(categoryId) {
        var categories = calendarCategories || [];
        if (!categories || categories.length === 0)
            return -1;

        if (!categoryId)
            return categories.length > 0 ? 0 : -1;

        for (var i = 0; i < categories.length; i++) {
            var category = categories[i];
            if (categoryIdentifier(category) === categoryId || category.title === categoryId)
                return i;

        }
        return categories.length > 0 ? 0 : -1;
    }

    function isCategoryEnabled(categoryId) {
        if (!categoryId)
            return true;

        var category = findCategory(categoryId);
        if (!category)
            return true;

        if (category.enabled === undefined || category.enabled === null)
            return true;

        return category.enabled;
    }

    function getCategoryColour(categoryId) {
        var category = findCategory(categoryId);
        if (category && category.colour)
            return category.colour;

        return Qt.rgba(Themes.lavender.r, Themes.lavender.g, Themes.lavender.b, 1);
    }

    function getCategoryBorderColour(categoryId) {
        var category = findCategory(categoryId);
        if (category && category.colour)
            return category.colour;

        return Themes.lavender;
    }

    function getCategoryName(categoryId) {
        var category = findCategory(categoryId);
        return category && category.title ? category.title : "";
    }

    function getDefaultCategoryId() {
        if (enabledCategories && enabledCategories.length > 0)
            return categoryIdentifier(enabledCategories[0]);

        if (calendarCategories && calendarCategories.length > 0)
            return categoryIdentifier(calendarCategories[0]);

        return "";
    }

    CalendarController {
        id: _calendarController
    }

    RowLayout {
        id: header

        function getMonth(month) {
            var months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
            return months[month];
        }


        Layout.fillWidth: true
        spacing: 0

        // Spacer to align with hour labels column below
        Item {
            Layout.preferredWidth: Themes.w_12
            Layout.fillHeight: true
        }

        // Centered month display (no navigation buttons)
        MouseArea {
            Layout.fillWidth: true
            Layout.preferredHeight: Themes.h_12
            Layout.alignment: Qt.AlignHCenter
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

        onCurrentDateChanged: {
            weekDayNumbers = getWeekDayNumbers(currentDate);
            weekDates = getWeekDates(currentDate);
        }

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
        Component.onCompleted: {
            // Trigger scroll when ScrollView becomes ready
            Qt.callLater(function() {
                Qt.callLater(function() {
                    if (flickable)
                        flickable.attemptScrollToCurrentTime();

                });
            });
        }
        onVisibleChanged: {
            if (visible) {
                flickable.hasScrolledToCurrentTime = false;
                Qt.callLater(function() {
                    Qt.callLater(function() {
                        if (flickable)
                            flickable.attemptScrollToCurrentTime();

                    });
                });
            }
        }

        Flickable {
            id: flickable

            property bool hasScrolledToCurrentTime: false

            function attemptScrollToCurrentTime() {
                // Only attempt if we haven't already scrolled and dimensions are valid
                if (hasScrolledToCurrentTime)
                    return ;

                if (height <= 0 || contentHeight <= 0 || scrollView.height <= 0) {
                    // Not ready yet, try again later
                    Qt.callLater(attemptScrollToCurrentTime);
                    return ;
                }
                scrollToCurrentTime();
            }

            function scrollToCurrentTime() {
                var now = new Date();
                var today = new Date(now.getFullYear(), now.getMonth(), now.getDate());
                var weekStart = weekDayHeader.getWeekStart(week.displayedDate);
                var weekEnd = new Date(weekStart);
                weekEnd.setDate(weekEnd.getDate() + 7);
                // Only scroll to current time if we're viewing the current week
                if (today >= weekStart && today < weekEnd) {
                    var hours = now.getHours();
                    var minutes = now.getMinutes();
                    var hourHeight = Math.max(Themes.h_12, scrollView.height / 24);
                    var currentTimeY = (hours + minutes / 60) * hourHeight;
                    // Scroll to show current time, with some offset to show context above
                    var targetY = Math.max(0, currentTimeY - scrollView.height / 3);
                    targetY = Math.min(targetY, contentHeight - scrollView.height);
                    contentY = targetY;
                    hasScrolledToCurrentTime = true;
                }
            }

            contentHeight: Math.max(Themes.h_12 * 24, scrollView.height / 24)
            contentWidth: parent.width
            boundsBehavior: Flickable.StopAtBounds
            Component.onCompleted: {
                // Delay to ensure ScrollView and content are fully laid out
                Qt.callLater(function() {
                    Qt.callLater(function() {
                        attemptScrollToCurrentTime();
                    });
                });
            }
            onHeightChanged: {
                if (!hasScrolledToCurrentTime && height > 0 && scrollView.height > 0)
                    Qt.callLater(attemptScrollToCurrentTime);

            }
            onContentHeightChanged: {
                if (!hasScrolledToCurrentTime && contentHeight > 0 && scrollView.height > 0)
                    Qt.callLater(attemptScrollToCurrentTime);

            }

            Connections {
                function onDisplayedDateChanged() {
                    // Reset scroll flag when date changes, so we can scroll again if viewing current week
                    flickable.hasScrolledToCurrentTime = false;
                    Qt.callLater(function() {
                        Qt.callLater(flickable.attemptScrollToCurrentTime);
                    });
                }

                target: week
            }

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
                    property var currentDragDayColumn: null
                    property var currentDragDayDate: null
                    property var dragStartY: 0
                    property var dragStartX: 0
                    property var dragStartTime: 0
                    property int dragStartDayIndex: -1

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
                            property var eventsList: {
                                // Recalculate when events, displayedDate or categories change
                                calendarController.events;
                                week.displayedDate;
                                week.calendarCategories;
                                var result = getEventsForDate(dayDate);
                                console.log("Day", dayDate, "has", result.length, "events");
                                return result;
                            }
                            property bool isToday: {
                                var today = new Date();
                                return dayDate.getDate() === today.getDate() && dayDate.getMonth() === today.getMonth() && dayDate.getFullYear() === today.getFullYear();
                            }
                            // Check if event should be visible for this day
                            property bool shouldShowEvent: {
                                // Only show events for today in the current week
                                return isToday;
                            }

                            function getEventsForDate(date) {
                                var result = [];
                                var formattedTargetDate = Qt.formatDate(date, "yyyy-MM-dd");
                                var totalEvents = calendarController.eventCount();
                                console.log("getEventsForDate: Checking", totalEvents, "events for date", formattedTargetDate);
                                
                                for (var i = 0; i < totalEvents; i++) {
                                    var evt = calendarController.eventAt(i);
                                    if (!evt) {
                                        console.log("Event", i, "is null");
                                        continue;
                                    }

                                    // Check if event has any timestamp on this date
                                    var hasTimestampOnDate = false;
                                    
                                    // First check the main date (backward compatibility)
                                    var evtDate = evt.date;
                                    if (evtDate) {
                                        var formattedEventDate = Qt.formatDate(evtDate, "yyyy-MM-dd");
                                        if (formattedEventDate === formattedTargetDate) {
                                            hasTimestampOnDate = true;
                                            console.log("Event", evt.title, "matches date via main date");
                                        }
                                    }
                                    
                                    // Also check all timestamps - use helper method to get QVariantList
                                    // IMPORTANT: Check timestamps even if main date matches, to ensure we get all days
                                    if (evt.timestampsAsVariantList) {
                                        var timestamps = evt.timestampsAsVariantList();
                                        console.log("Event", evt.title, "has timestamps (via variant list):", timestamps.length);
                                        for (var j = 0; j < timestamps.length; j++) {
                                            var ts = timestamps[j];
                                            if (!ts) {
                                                console.log("Timestamp", j, "is null");
                                                continue;
                                            }
                                            
                                            // Handle QDateTime from QVariantMap - try multiple formats
                                            var tsDate = null;
                                            
                                            // Try milliseconds first (most reliable)
                                            if (ts.startDateMs !== undefined) {
                                                tsDate = new Date(ts.startDateMs);
                                            }
                                            // Try string
                                            else if (ts.startDateStr) {
                                                tsDate = new Date(ts.startDateStr);
                                            }
                                            // Try QDateTime object
                                            else if (ts.startDate) {
                                                var qdt = ts.startDate;
                                                if (qdt && typeof qdt.getTime === 'function') {
                                                    tsDate = qdt;
                                                } else if (qdt && typeof qdt.toMSecsSinceEpoch === 'function') {
                                                    tsDate = new Date(qdt.toMSecsSinceEpoch());
                                                } else if (typeof qdt === 'string') {
                                                    tsDate = new Date(qdt);
                                                }
                                            }
                                            
                                            if (tsDate && tsDate.getTime) {
                                                var formattedTsDate = Qt.formatDate(tsDate, "yyyy-MM-dd");
                                                console.log("Comparing timestamp", j, "date", formattedTsDate, "with target", formattedTargetDate);
                                                if (formattedTsDate === formattedTargetDate) {
                                                    hasTimestampOnDate = true;
                                                    console.log("Event", evt.title, "matches date via timestamp", j);
                                                    break;
                                                }
                                            } else {
                                                console.log("Could not convert timestamp startDate to Date. startDateMs:", ts.startDateMs, "startDateStr:", ts.startDateStr, "startDate:", ts.startDate);
                                            }
                                        }
                                    }
                                    
                                    if (hasTimestampOnDate) {
                                        if (evt.categoryId && !week.isCategoryEnabled(evt.categoryId))
                                            continue;

                                        result.push(evt);
                                        console.log("Added event", evt.title, "to result");
                                    }
                                }
                                console.log("getEventsForDate: Returning", result.length, "events");
                                return result;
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
                            
                            function getTimestampsForEvent(event) {
                                if (!event || !event.timestamps) return [];
                                var tsList = event.timestamps;
                                var arr = [];
                                // Try to access QList - it should support length and array indexing
                                try {
                                    var count = tsList.length || tsList.size || 0;
                                    for (var i = 0; i < count; i++) {
                                        var ts = tsList[i] || tsList.at ? tsList.at(i) : null;
                                        if (ts) arr.push(ts);
                                    }
                                } catch (e) {
                                    console.log("Error accessing timestamps:", e);
                                }
                                return arr;
                            }

                            function dateWithHour(baseDate, hourValue) {
                                // Ensure baseDate is a proper Date object
                                var dateObj = baseDate;
                                if (!(dateObj instanceof Date)) {
                                    if (typeof dateObj.getTime === 'function') {
                                        dateObj = new Date(dateObj.getTime());
                                    } else {
                                        dateObj = new Date(dateObj);
                                    }
                                }
                                
                                var result = new Date(dateObj);
                                var hours = Math.floor(hourValue);
                                var minutes = Math.round((hourValue - hours) * 60);
                                result.setHours(hours);
                                result.setMinutes(minutes);
                                result.setSeconds(0);
                                result.setMilliseconds(0);
                                
                                console.log("dateWithHour: baseDate:", baseDate, "hourValue:", hourValue, "result:", result.toString());
                                
                                return result;
                            }

                            width: dayColumnsRow.dayWidth
                            height: parent.height
                            hoverEnabled: true
                            preventStealing: true
                            onPressed: (mouse) => {
                                // Check if we're in timestamp adding mode
                                if (eventCreatorModal.isAddingTimestamp) {
                                    flickable.interactive = false;
                                    eventCreatorModal.activeDayColumn = dayColumn;
                                    eventCreatorModal.activeDayDate = dayDate;
                                    
                                    // Initialize global drag tracking - allow dragging to ANY day
                                    dayColumnsRow.currentDragDayColumn = dayColumn;
                                    dayColumnsRow.currentDragDayDate = dayDate;
                                    
                                    console.log("onPressed (timestamp mode): dayIndex:", index, "dayDate:", dayDate, "currentDragDayDate set to:", dayColumnsRow.currentDragDayDate);
                                    
                                    var clampedY = Math.max(0, Math.min(mouse.y, height));
                                    var cellHeight = height / 24 / 4;
                                    var roundedY = Math.floor(clampedY / cellHeight) * cellHeight;
                                    roundedY = Math.max(0, Math.min(roundedY, height));
                                    
                                    // Store drag start in global coordinates relative to dayColumnsRow
                                    // This allows dragging across different day columns
                                    var globalStartPos = mapToItem(dayColumnsRow, mouse.x, clampedY);
                                    dayColumnsRow.dragStartY = globalStartPos.y;
                                    dayColumnsRow.dragStartX = globalStartPos.x; // Store X too for day detection
                                    dayColumnsRow.dragStartTime = (roundedY / height) * 24;
                                    dayColumnsRow.dragStartDayIndex = index; // Store which day we started on
                                    
                                    eventCreator.y = roundedY;
                                    eventCreator.startTime = (roundedY / height) * 24;
                                    eventCreator.height = (15 / 60 / 24) * height;
                                    eventCreator.endTime = eventCreator.startTime + (15 / 60);
                                    eventCreator.visible = true;
                                    // Position eventCreator relative to this day column
                                    eventCreator.parent = dayColumn;
                                    eventCreator.x = 0;
                                } else {
                                    // Normal event creation mode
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
                                    eventCreator.parent = dayColumn;
                                    eventCreator.x = 0;
                                }
                            }
                            onPositionChanged: (mouse) => {
                                if (!pressed)
                                    return ;

                                // Handle both normal and timestamp adding modes
                                if (eventCreatorModal.isAddingTimestamp && eventCreatorModal.activeDayColumn) {
                                    // Get global mouse position relative to dayColumnsRow
                                    // This allows dragging across different day columns
                                    var globalPos = mapToItem(dayColumnsRow, mouse.x, mouse.y);
                                    var dayWidth = dayColumnsRow.dayWidth;
                                    var currentDayIndex = Math.floor(globalPos.x / dayWidth);
                                    currentDayIndex = Math.max(0, Math.min(6, currentDayIndex));
                                    
                                    // Find the day column and date at current mouse position
                                    // Get the date for the target day index - this is the key for cross-day dragging
                                    var targetDayDate = null;
                                    if (weekDayHeader.weekDates && weekDayHeader.weekDates[currentDayIndex]) {
                                        targetDayDate = weekDayHeader.weekDates[currentDayIndex];
                                    } else {
                                        // Fallback to current day if weekDates not available
                                        targetDayDate = dayDate;
                                    }
                                    
                                    // Try to find the dayColumn MouseArea at this index for visual positioning
                                    var targetDayColumn = null;
                                    var dayColumns = dayColumnsRow.children;
                                    for (var i = 0; i < dayColumns.length; i++) {
                                        var child = dayColumns[i];
                                        if (child && child.hasOwnProperty("dayIndex") && child.dayIndex === currentDayIndex) {
                                            targetDayColumn = child;
                                            break;
                                        }
                                    }
                                    
                                    // Update the drag tracking with the target day (which might be different from start day!)
                                    if (targetDayColumn) {
                                        dayColumnsRow.currentDragDayColumn = targetDayColumn;
                                        dayColumnsRow.currentDragDayDate = targetDayDate;
                                    } else {
                                        // Use original dayColumn for visual positioning, but use target date for timestamp
                                        dayColumnsRow.currentDragDayColumn = dayColumn;
                                        dayColumnsRow.currentDragDayDate = targetDayDate;
                                        targetDayColumn = dayColumn;
                                    }
                                    
                                    // Ensure we have a valid date - if targetDayDate is null, use the targetDayColumn's dayDate
                                    if (!dayColumnsRow.currentDragDayDate && targetDayColumn) {
                                        dayColumnsRow.currentDragDayDate = targetDayColumn.dayDate;
                                        console.log("WARNING: targetDayDate was null, using targetDayColumn.dayDate:", targetDayColumn.dayDate);
                                    }
                                    
                                    console.log("Dragging to day index", currentDayIndex, "targetDayDate:", targetDayDate, "currentDragDayDate:", dayColumnsRow.currentDragDayDate, "start day index:", dayColumnsRow.dragStartDayIndex);
                                    
                                    if (!targetDayColumn) {
                                        return; // Can't proceed without a target
                                    }
                                    
                                    // Calculate Y relative to target day column
                                    // Use global Y coordinate which works across all columns
                                    var clampedY = Math.max(0, Math.min(globalPos.y, targetDayColumn.height));
                                    var cellHeight = targetDayColumn.height / 24 / 4;
                                    
                                    // Calculate start and end times based on drag start and current position
                                    // Both startY and endY are in global coordinates relative to dayColumnsRow
                                    // This allows dragging across different day columns seamlessly
                                    var startY = Math.min(dayColumnsRow.dragStartY, clampedY);
                                    var endY = Math.max(dayColumnsRow.dragStartY, clampedY);
                                    startY = Math.floor(startY / cellHeight) * cellHeight;
                                    endY = Math.ceil(endY / cellHeight) * cellHeight;
                                    startY = Math.max(0, startY);
                                    endY = Math.min(endY, targetDayColumn.height);
                                    
                                    var startTime = (startY / targetDayColumn.height) * 24;
                                    var endTime = (endY / targetDayColumn.height) * 24;
                                    
                                    // Move eventCreator to target day column (which might be different from where we started!)
                                    eventCreator.parent = targetDayColumn;
                                    eventCreator.x = 0;
                                    eventCreator.y = startY;
                                    eventCreator.height = endY - startY;
                                    eventCreator.startTime = startTime;
                                    eventCreator.endTime = endTime;
                                    eventCreator.visible = true;
                                    
                                    // Visual feedback: show which day we're dragging on
                                    console.log("Dragging on day:", targetDayDate, "time range:", startTime, "-", endTime);
                                } else if (!eventCreatorModal.isAddingTimestamp) {
                                    // Normal event creation mode
                                    var clampedY2 = Math.max(0, Math.min(mouse.y, height));
                                    var minY2 = Math.min(eventCreator.y, clampedY2);
                                    var maxY2 = Math.max(eventCreator.y, clampedY2);
                                    var cellHeight2 = height / 24 / 4;
                                    minY2 = Math.floor(minY2 / cellHeight2) * cellHeight2;
                                    maxY2 = Math.ceil(maxY2 / cellHeight2) * cellHeight2;
                                    minY2 = Math.max(0, minY2);
                                    maxY2 = Math.min(maxY2, height);
                                    eventCreator.y = minY2;
                                    eventCreator.height = maxY2 - minY2;
                                    eventCreator.startTime = (minY2 / height) * 24;
                                    eventCreator.endTime = (maxY2 / height) * 24;
                                }
                            }
                            onReleased: (mouse) => {
                                flickable.interactive = true;
                                var startTime = Math.max(0, Math.min(eventCreator.startTime, 24));
                                var endTime = Math.max(0, Math.min(eventCreator.endTime, 24));
                                
                                if (eventCreatorModal.isAddingTimestamp && dayColumnsRow.currentDragDayColumn) {
                                    // Add timestamp from the current drag day column
                                    // This could be a different day than where we started!
                                    var dragDayColumn = dayColumnsRow.currentDragDayColumn;
                                    var dragDayDate = dayColumnsRow.currentDragDayDate;
                                    
                                    console.log("onReleased: isAddingTimestamp=true, dragDayColumn:", dragDayColumn, "dragDayDate:", dragDayDate);
                                    console.log("onReleased: currentDragDayDate from dayColumnsRow:", dayColumnsRow.currentDragDayDate);
                                    console.log("onReleased: dragDayColumn.dayDate:", dragDayColumn ? dragDayColumn.dayDate : "null");
                                    
                                    if (!dragDayDate) {
                                        // Fallback to the day column's date
                                        if (dragDayColumn && dragDayColumn.dayDate) {
                                            dragDayDate = dragDayColumn.dayDate;
                                            console.log("onReleased: Using fallback dragDayColumn.dayDate:", dragDayDate);
                                        } else {
                                            console.log("ERROR: No valid date found for timestamp!");
                                            eventCreator.visible = false;
                                            return;
                                        }
                                    }
                                    
                                    // Ensure dragDayDate is a proper Date object
                                    if (dragDayDate && typeof dragDayDate.getTime !== 'function') {
                                        dragDayDate = new Date(dragDayDate);
                                        console.log("onReleased: Converted dragDayDate to Date object:", dragDayDate);
                                    }
                                    
                                    if (endTime > startTime && dragDayDate && dragDayDate.getTime) {
                                        var startDateTime = dragDayColumn.dateWithHour(dragDayDate, startTime);
                                        var endDateTime = dragDayColumn.dateWithHour(dragDayDate, endTime);
                                        
                                        console.log("Adding timestamp for day:", dragDayDate.toString(), "from", startTime, "to", endTime);
                                        console.log("StartDateTime:", startDateTime.toString(), "EndDateTime:", endDateTime.toString());
                                        console.log("Current timestampModel count before add:", eventCreatorModal.timestampModel ? eventCreatorModal.timestampModel.count : 0);
                                        
                                        var success = eventCreatorModal.addTimestampToList(startDateTime, endDateTime);
                                        
                                        console.log("addTimestampToList returned:", success);
                                        console.log("Current timestampModel count after add:", eventCreatorModal.timestampModel ? eventCreatorModal.timestampModel.count : 0);
                                        
                                        // Verify the timestamp was added
                                        if (eventCreatorModal.timestampModel) {
                                            for (var i = 0; i < eventCreatorModal.timestampModel.count; i++) {
                                                var item = eventCreatorModal.timestampModel.get(i);
                                                console.log("Timestamp", i, ":", item.startDateTime ? item.startDateTime.toString() : "no startDateTime", "to", item.endDateTime ? item.endDateTime.toString() : "no endDateTime");
                                            }
                                        }
                                    } else {
                                        console.log("ERROR: Invalid timestamp - endTime:", endTime, "startTime:", startTime, "dragDayDate:", dragDayDate);
                                    }
                                    
                                    eventCreator.visible = false;
                                    // Don't clear currentDragDayColumn/Date yet - keep them until modal reopens
                                    dayColumnsRow.dragStartDayIndex = -1;
                                    eventCreatorModal.activeDayColumn = null;
                                    eventCreatorModal.activeDayDate = null;
                                    // Reopen modal to show updated timestamp list
                                    eventCreatorModal.open();
                                    // Now clear the drag state after modal is opened
                                    dayColumnsRow.currentDragDayColumn = null;
                                    dayColumnsRow.currentDragDayDate = null;
                                } else if (!eventCreatorModal.isAddingTimestamp) {
                                    // Normal event creation - open modal and initialize with first timestamp
                                    if (endTime > startTime) {
                                        var startDt = dayColumn.dateWithHour(dayDate, startTime);
                                        var endDt = dayColumn.dateWithHour(dayDate, endTime);
                                        // Clear existing timestamps and add this one
                                        if (timestampModel) {
                                            timestampModel.clear();
                                        }
                                        eventCreatorModal.addTimestampToList(startDt, endDt);
                                    }
                                    eventCreatorModal.open();
                                }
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
                                property var currentDayDate: dayColumnsRow.currentDragDayDate

                                width: parent.width
                                visible: false
                                color: Themes.lavender
                                radius: Themes.rounded_sm

                                Column {
                                    anchors.centerIn: parent
                                    spacing: Themes.m_1

                                    CustomText {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        visible: eventCreatorModal.isAddingTimestamp && eventCreator.currentDayDate
                                        text: {
                                            if (!eventCreator.currentDayDate) return "";
                                            var months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
                                            var days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
                                            var dateObj = eventCreator.currentDayDate;
                                            if (!dateObj) return "";
                                            var date = new Date(dateObj);
                                            if (isNaN(date.getTime())) return "";
                                            return days[date.getDay()] + " " + months[date.getMonth()] + " " + date.getDate();
                                        }
                                        // font.pointSize: Themes.text_xxs  // Commented out to fix undefined error
                                        font.pointSize: 10  // Temporary default value
                                        color: Themes.base
                                        font.weight: Themes.font_bold
                                    }

                                    CustomText {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        text: {
                                            // Safely handle undefined startTime/endTime
                                            var start = (eventCreator.startTime !== undefined && eventCreator.startTime !== null) ? eventCreator.startTime : 0;
                                            var end = (eventCreator.endTime !== undefined && eventCreator.endTime !== null) ? eventCreator.endTime : 0;
                                            return formatTime12Hour(start) + " - " + formatTime12Hour(end);
                                        }

                                        font {
                                            pointSize: Themes.text_xs
                                        }

                                    }
                                }

                                Modal {
                                    id: eventCreatorModal

                                    property var eventTitleField
                                    property var eventLocationField
                                    property var eventDueDateField
                                    property var eventNotesField
                                    property string selectedCategoryId: week.getDefaultCategoryId()
                                    property bool isAddingTimestamp: false
                                    property var activeDayColumn: null
                                    property var activeDayDate: null
                                    property var timestampModel: null

                                    function ensureSelectedCategory() {
                                        if (!week.isCategoryInList(selectedCategoryId))
                                            selectedCategoryId = week.getDefaultCategoryId();

                                    }

                                    function dateToQDateTime(jsDate) {
                                        // Convert JavaScript Date to a format C++ can handle
                                        // QML/Qt automatically converts Date to QDateTime when passed to C++
                                        // But we need to ensure it's a proper Date object
                                        if (!jsDate) return null;
                                        if (jsDate instanceof Date) {
                                            return jsDate;
                                        }
                                        if (typeof jsDate === 'number') {
                                            return new Date(jsDate);
                                        }
                                        if (typeof jsDate === 'string') {
                                            return new Date(jsDate);
                                        }
                                        if (jsDate.getTime) {
                                            return jsDate;
                                        }
                                        return null;
                                    }

                                    function formatTimestampDisplay(timestamp) {
                                        if (!timestamp)
                                            return "";
                                        
                                        var startDate, endDate;
                                        
                                        // Handle both Date objects and timestamps
                                        if (timestamp.startDateTime && timestamp.endDateTime) {
                                            startDate = timestamp.startDateTime;
                                            endDate = timestamp.endDateTime;
                                        } else if (timestamp.startDate && timestamp.endDate) {
                                            startDate = new Date(timestamp.startDate);
                                            endDate = new Date(timestamp.endDate);
                                        } else {
                                            return "";
                                        }
                                        
                                        if (!startDate || !endDate)
                                            return "";
                                        
                                        var months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
                                        var startMonth = months[startDate.getMonth()];
                                        var startDay = startDate.getDate();
                                        
                                        var startHour = startDate.getHours();
                                        var startMin = startDate.getMinutes();
                                        var startMinStr = startMin < 10 ? "0" + startMin : startMin.toString();
                                        var startPeriod = startHour < 12 ? "AM" : "PM";
                                        var startHour12 = startHour === 0 ? 12 : (startHour > 12 ? startHour - 12 : startHour);
                                        
                                        var endHour = endDate.getHours();
                                        var endMin = endDate.getMinutes();
                                        var endMinStr = endMin < 10 ? "0" + endMin : endMin.toString();
                                        var endPeriod = endHour < 12 ? "AM" : "PM";
                                        var endHour12 = endHour === 0 ? 12 : (endHour > 12 ? endHour - 12 : endHour);
                                        
                                        return startMonth + " " + startDay + ", " + startHour12 + ":" + startMinStr + " " + startPeriod + " - " + endHour12 + ":" + endMinStr + " " + endPeriod;
                                    }

                                    function addTimestampToList(startDateTime, endDateTime) {
                                        console.log("addTimestampToList called with startDateTime:", startDateTime, "endDateTime:", endDateTime);
                                        
                                        // Validation: check for valid dates and valid range
                                        if (!startDateTime || !endDateTime) {
                                            console.log("addTimestampToList: Invalid dates - startDateTime:", startDateTime, "endDateTime:", endDateTime);
                                            return false;
                                        }
                                        
                                        // Ensure we have Date objects
                                        if (typeof startDateTime.getTime !== 'function') {
                                            startDateTime = new Date(startDateTime);
                                        }
                                        if (typeof endDateTime.getTime !== 'function') {
                                            endDateTime = new Date(endDateTime);
                                        }
                                        
                                        // Check if end is after start
                                        if (startDateTime >= endDateTime) {
                                            console.log("addTimestampToList: Invalid time range - start:", startDateTime, "end:", endDateTime);
                                            return false;
                                        }
                                        
                                        if (!timestampModel) {
                                            console.log("addTimestampToList: timestampModel is null!");
                                            return false;
                                        }
                                        
                                        console.log("addTimestampToList: Current model count:", timestampModel.count);
                                        
                                        // Store the Date objects AND millisecond timestamps for reliability
                                        var newItem = {
                                            startDate: startDateTime.getTime(),
                                            endDate: endDateTime.getTime(),
                                            startDateTime: startDateTime,
                                            endDateTime: endDateTime
                                        };
                                        
                                        console.log("addTimestampToList: Adding item:", newItem.startDate, "to", newItem.endDate);
                                        
                                        timestampModel.append(newItem);
                                        
                                        console.log("addTimestampToList: Model count after append:", timestampModel.count);
                                        
                                        // Sort timestamps chronologically
                                        var items = [];
                                        for (var i = 0; i < timestampModel.count; i++) {
                                            var item = timestampModel.get(i);
                                            // Preserve both Date objects and millisecond timestamps
                                            items.push({
                                                startDate: item.startDate,
                                                endDate: item.endDate,
                                                startDateTime: item.startDateTime,
                                                endDateTime: item.endDateTime
                                            });
                                        }
                                        
                                        console.log("addTimestampToList: Collected", items.length, "items for sorting");
                                        
                                        items.sort(function(a, b) {
                                            return a.startDate - b.startDate;
                                        });
                                        
                                        timestampModel.clear();
                                        for (var j = 0; j < items.length; j++) {
                                            timestampModel.append(items[j]);
                                        }
                                        
                                        console.log("addTimestampToList: Final model count after sort:", timestampModel.count);
                                        
                                        return true;
                                    }

                                    function removeTimestamp(index) {
                                        if (!timestampModel) {
                                            return;
                                        }
                                        if (index >= 0 && index < timestampModel.count) {
                                            timestampModel.remove(index);
                                        }
                                    }

                                    function saveEvent() {
                                        if (!timestampModel || timestampModel.count === 0) {
                                            // At least one timestamp required
                                            return;
                                        }
                                        
                                        var selectedCategory = week.getCategoryById(selectedCategoryId);
                                        var categoryId = selectedCategory ? week.categoryIdentifier(selectedCategory) : "";
                                        var categoryName = selectedCategory && selectedCategory.title ? selectedCategory.title : "";
                                        var title = eventTitleField.text || "Untitled Event";
                                        var location = eventLocationField.text;
                                        var notes = eventNotesField.text;
                                        
                                        // Collect all timestamps as DateTime pairs
                                        var timestampPairs = [];
                                        for (var i = 0; i < timestampModel.count; i++) {
                                            var item = timestampModel.get(i);
                                            
                                            // Ensure we have Date objects - reconstruct if needed
                                            var startDateTime, endDateTime;
                                            
                                            // Try to get startDateTime
                                            if (item.startDateTime) {
                                                if (item.startDateTime instanceof Date) {
                                                    startDateTime = item.startDateTime;
                                                } else if (typeof item.startDateTime === 'object' && item.startDateTime.getTime) {
                                                    // It's a Date object but instanceof check failed
                                                    startDateTime = item.startDateTime;
                                                } else if (item.startDate) {
                                                    // Reconstruct from timestamp
                                                    startDateTime = new Date(item.startDate);
                                                }
                                            } else if (item.startDate) {
                                                startDateTime = new Date(item.startDate);
                                            }
                                            
                                            // Try to get endDateTime
                                            if (item.endDateTime) {
                                                if (item.endDateTime instanceof Date) {
                                                    endDateTime = item.endDateTime;
                                                } else if (typeof item.endDateTime === 'object' && item.endDateTime.getTime) {
                                                    // It's a Date object but instanceof check failed
                                                    endDateTime = item.endDateTime;
                                                } else if (item.endDate) {
                                                    // Reconstruct from timestamp
                                                    endDateTime = new Date(item.endDate);
                                                }
                                            } else if (item.endDate) {
                                                endDateTime = new Date(item.endDate);
                                            }
                                            
                                            // Validate the dates
                                            if (!startDateTime || !endDateTime) {
                                                console.log("Skipping invalid timestamp at index", i);
                                                continue;
                                            }
                                            
                                            if (startDateTime >= endDateTime) {
                                                console.log("Skipping invalid time range at index", i);
                                                continue;
                                            }
                                            
                                            // Ensure we have proper Date objects
                                            var startDate = dateToQDateTime(startDateTime);
                                            var endDate = dateToQDateTime(endDateTime);
                                            
                                            if (!startDate || !endDate) {
                                                console.log("Failed to convert dates at index", i);
                                                continue;
                                            }
                                            
                                            timestampPairs.push({
                                                start: startDate,
                                                end: endDate
                                            });
                                            
                                            console.log("Added timestamp pair", i, ":", startDate.toString(), "to", endDate.toString());
                                        }
                                        
                                        console.log("Total timestamp pairs to save:", timestampPairs.length);
                                        
                                        if (timestampPairs.length === 0) {
                                            console.log("ERROR: No valid timestamp pairs to save!");
                                            return;
                                        }
                                        
                                        if (timestampPairs.length === 0) {
                                            return;
                                        }
                                        
                                        // Use the first timestamp for the initial date/time (for backward compatibility)
                                        var firstTimestamp = timestampModel.get(0);
                                        var startDateTime = firstTimestamp.startDateTime instanceof Date ? firstTimestamp.startDateTime : (firstTimestamp.startDate ? new Date(firstTimestamp.startDate) : null);
                                        var endDateTime = firstTimestamp.endDateTime instanceof Date ? firstTimestamp.endDateTime : (firstTimestamp.endDate ? new Date(firstTimestamp.endDate) : null);
                                        
                                        console.log("Calling addEventWithTimestamps with", timestampPairs.length, "timestamp pairs");
                                        var createdEvent = calendarController.addEventWithTimestamps(title, notes, location, timestampPairs, categoryId, categoryName, eventDueDateField.text);
                                        console.log("Event created:", createdEvent ? "SUCCESS" : "FAILED");
                                        if (createdEvent) {
                                            console.log("Event title:", createdEvent.title);
                                            console.log("Event has", createdEvent.timestampsAsVariantList ? createdEvent.timestampsAsVariantList().length : 0, "timestamps");
                                        }
                                        console.log("Total events in controller after save:", calendarController.eventCount());
                                        
                                        // Reset all state
                                        eventTitleField.text = "";
                                        eventLocationField.text = "";
                                        eventDueDateField.text = Qt.formatDate(dayColumn.dayDate, "MMM dd, yyyy");
                                        eventNotesField.text = "";
                                        selectedCategoryId = week.getDefaultCategoryId();
                                        if (timestampModel) {
                                            timestampModel.clear();
                                        }
                                        isAddingTimestamp = false;
                                        activeDayColumn = null;
                                        activeDayDate = null;
                                        eventCreatorModal.close();
                                    }

                                    parent: Overlay.overlay
                                    width: parent ? parent.width : 0
                                    height: parent ? parent.height : 0
                                    onClosed: {
                                        console.log("eventCreatorModal.onClosed: isAddingTimestamp:", isAddingTimestamp, "timestampModel count:", timestampModel ? timestampModel.count : 0);
                                        eventCreator.visible = false;
                                        // Don't reset isAddingTimestamp here - allow user to continue adding
                                        // isAddingTimestamp = false;
                                        activeDayColumn = null;
                                        activeDayDate = null;
                                        // Don't clear timestampModel - keep timestamps when modal is closed for adding more
                                        // Verify timestamps are still in model
                                        if (timestampModel) {
                                            console.log("eventCreatorModal.onClosed: Preserving", timestampModel.count, "timestamps in model");
                                            for (var i = 0; i < timestampModel.count; i++) {
                                                var item = timestampModel.get(i);
                                                console.log("  Timestamp", i, ":", item.startDateTime ? item.startDateTime.toString() : "no startDateTime");
                                            }
                                        }
                                    }
                                    
                                    onOpened: {
                                        console.log("eventCreatorModal.onOpened: isAddingTimestamp:", isAddingTimestamp, "timestampModel count:", timestampModel ? timestampModel.count : 0);
                                        
                                        // Don't clear timestampModel when reopening - preserve all added timestamps
                                        // Only reset if this is a completely fresh open (not from timestamp adding mode)
                                        if (!isAddingTimestamp && timestampModel && timestampModel.count === 0) {
                                            // This is a fresh open, not from timestamp adding mode
                                            console.log("eventCreatorModal.onOpened: Fresh open detected");
                                        } else if (isAddingTimestamp) {
                                            console.log("eventCreatorModal.onOpened: Reopening in timestamp adding mode, preserving", timestampModel ? timestampModel.count : 0, "timestamps");
                                        }
                                    }
                                    Component.onCompleted: ensureSelectedCategory()

                                    Connections {
                                        function onCalendarCategoriesChanged() {
                                            ensureSelectedCategory();
                                        }

                                        target: week
                                    }

                                    background: Rectangle {
                                        color: Qt.rgba(0, 0, 0, 0.45)

                                        MouseArea {
                                            anchors.fill: parent
                                            onClicked: {
                                                if (!eventCreatorModal.isAddingTimestamp) {
                                                    eventCreatorModal.close();
                                                } else {
                                                    // When in timestamp adding mode, clicking background cancels the mode
                                                    eventCreatorModal.isAddingTimestamp = false;
                                                    eventCreatorModal.activeDayColumn = null;
                                                    eventCreatorModal.activeDayDate = null;
                                                }
                                            }
                                            z: 0
                                        }

                                    }

                                    contentItem: Item {
                                        anchors.fill: parent

                                        DialogCard {
                                            id: creatorDialogCard

                                            anchors.centerIn: parent
                                            maximumWidth: 900
                                            contentImplicitHeight: contentRow.implicitHeight
                                            z: 1

                                            MouseArea {
                                                anchors.fill: parent
                                                acceptedButtons: Qt.LeftButton
                                                onClicked: (mouse) => {
                                                    mouse.accepted = true;
                                                }
                                            }

                                            RowLayout {
                                                id: contentRow

                                                anchors.fill: parent
                                                spacing: Themes.m_4

                                                // LEFT COLUMN ---------------------------------------------------
                                                ColumnLayout {
                                                    Layout.fillWidth: true
                                                    spacing: Themes.m_2

                                                    // Task name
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
                                                            id: taskNameField

                                                            width: parent.width
                                                            placeholderText: qsTr("Assignment 1")
                                                            font.family: Themes.defaultFont
                                                            font.pointSize: Themes.text_base
                                                            color: Themes.lavender
                                                            padding: Themes.p_2
                                                            placeholderTextColor: Themes.subtext0
                                                            Component.onCompleted: eventCreatorModal.eventTitleField = taskNameField

                                                            background: Rectangle {
                                                                radius: Themes.rounded_sm
                                                                border.color: Themes.surface0
                                                                color: "transparent"
                                                            }

                                                        }

                                                    }

                                                    // Location
                                                    Column {
                                                        Layout.fillWidth: true
                                                        spacing: Themes.m_2

                                                        Label {
                                                            width: parent.width
                                                            text: qsTr("Location")
                                                            font.family: Themes.defaultFont
                                                            font.pointSize: Themes.text_base
                                                            color: Themes.text
                                                            font.weight: Themes.font_bold
                                                        }

                                                        TextField {
                                                            id: locationField

                                                            width: parent.width
                                                            placeholderText: qsTr("Add location")
                                                            font.family: Themes.defaultFont
                                                            font.pointSize: Themes.text_base
                                                            color: Themes.lavender
                                                            padding: Themes.p_2
                                                            placeholderTextColor: Themes.subtext0
                                                            Component.onCompleted: eventCreatorModal.eventLocationField = locationField

                                                            background: Rectangle {
                                                                radius: Themes.rounded_sm
                                                                border.color: Themes.surface0
                                                                color: "transparent"
                                                            }

                                                        }

                                                    }

                                                    // Category
                                                    Column {
                                                        Layout.fillWidth: true
                                                        spacing: Themes.m_2

                                                        Label {
                                                            width: parent.width
                                                            text: qsTr("Category")
                                                            font.family: Themes.defaultFont
                                                            font.pointSize: Themes.text_base
                                                            color: Themes.text
                                                            font.weight: Themes.font_bold
                                                        }

                                                        ComboBox {
                                                            id: createCategoryCombo

                                                            Layout.fillWidth: true
                                                            model: week.calendarCategories
                                                            textRole: "title"
                                                            enabled: count > 0
                                                            currentIndex: week.indexForCategoryId(eventCreatorModal.selectedCategoryId)
                                                            displayText: count === 0 ? qsTr("No categories available") : currentText
                                                            font.family: Themes.defaultFont
                                                            font.pointSize: Themes.text_base
                                                            onActivated: {
                                                                var category = week.getCategoryByIndex(currentIndex);
                                                                if (category)
                                                                    eventCreatorModal.selectedCategoryId = week.categoryIdentifier(category);
                                                                else
                                                                    eventCreatorModal.selectedCategoryId = "";
                                                            }

                                                            background: Rectangle {
                                                                radius: Themes.rounded_sm
                                                                border.color: Themes.surface0
                                                                color: Themes.surface0
                                                            }

                                                            contentItem: Text {
                                                                text: createCategoryCombo.displayText
                                                                font: createCategoryCombo.font
                                                                color: Themes.lavender
                                                                verticalAlignment: Text.AlignVCenter
                                                                leftPadding: Themes.p_2
                                                            }

                                                            popup: Popup {
                                                                y: createCategoryCombo.height - 1
                                                                width: createCategoryCombo.width
                                                                implicitHeight: contentItem.implicitHeight
                                                                padding: 1

                                                                contentItem: ListView {
                                                                    clip: true
                                                                    implicitHeight: contentHeight
                                                                    model: createCategoryCombo.popup.visible ? createCategoryCombo.delegateModel : null
                                                                    currentIndex: createCategoryCombo.highlightedIndex

                                                                    ScrollIndicator.vertical: ScrollIndicator {
                                                                    }

                                                                }

                                                                background: Rectangle {
                                                                    radius: Themes.rounded_sm
                                                                    border.color: Themes.surface0
                                                                    color: Themes.surface0
                                                                }

                                                            }

                                                            delegate: ItemDelegate {
                                                                width: createCategoryCombo.width
                                                                text: model[createCategoryCombo.textRole]
                                                                font: createCategoryCombo.font
                                                                highlighted: createCategoryCombo.highlightedIndex === index

                                                                background: Rectangle {
                                                                    color: parent.highlighted ? Themes.surface1 : "transparent"
                                                                }

                                                            }

                                                        }

                                                    }

                                                    // Due date
                                                    Column {
                                                        Layout.fillWidth: true
                                                        spacing: Themes.m_2

                                                        Label {
                                                            width: parent.width
                                                            text: qsTr("Due Date")
                                                            font.family: Themes.defaultFont
                                                            font.pointSize: Themes.text_base
                                                            color: Themes.text
                                                            font.weight: Themes.font_bold
                                                        }

                                                        TextField {
                                                            id: dueDateField

                                                            width: parent.width
                                                            placeholderText: Qt.formatDate(dayColumn.dayDate, "MMM dd, yyyy")
                                                            text: Qt.formatDate(dayColumn.dayDate, "MMM dd, yyyy")
                                                            font.family: Themes.defaultFont
                                                            font.pointSize: Themes.text_base
                                                            color: Themes.lavender
                                                            padding: Themes.p_2
                                                            placeholderTextColor: Themes.subtext0
                                                            Component.onCompleted: eventCreatorModal.eventDueDateField = dueDateField

                                                            background: Rectangle {
                                                                radius: Themes.rounded_sm
                                                                border.color: Themes.surface0
                                                                color: "transparent"
                                                            }

                                                        }

                                                    }

                                                    // Notes
                                                    TextArea {
                                                        id: notesField

                                                        wrapMode: Text.WordWrap
                                                        Layout.fillWidth: true
                                                        Layout.fillHeight: true
                                                        placeholderText: qsTr("Notes(optional)")
                                                        font.family: Themes.defaultFont
                                                        font.pointSize: Themes.text_base
                                                        color: Themes.lavender
                                                        padding: Themes.p_2
                                                        placeholderTextColor: Themes.subtext0
                                                        Component.onCompleted: eventCreatorModal.eventNotesField = notesField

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
                                                            text: "Cancel"
                                                            onClicked: {
                                                                // Reset all state when canceling
                                                                if (timestampModel) {
                                                                    timestampModel.clear();
                                                                }
                                                                isAddingTimestamp = false;
                                                                activeDayColumn = null;
                                                                activeDayDate = null;
                                                                eventCreatorModal.close();
                                                            }
                                                        }

                                                        CustomButton {
                                                            text: "Save"
                                                            enabled: timestampModel && timestampModel.count > 0
                                                            onClicked: eventCreatorModal.saveEvent()
                                                        }

                                                    }

                                                }

                                                // RIGHT COLUMN ---------------------------------------------------
                                                ColumnLayout {
                                                    Layout.preferredWidth: 200
                                                    spacing: Themes.m_2

                                                    RowLayout {
                                                        Layout.fillWidth: true
                                                        
                                                        Label {
                                                            Layout.fillWidth: true
                                                            text: qsTr("Timestamps") + (timestampModel ? " (" + timestampModel.count + ")" : "")
                                                            font.family: Themes.defaultFont
                                                            font.pointSize: Themes.text_base
                                                            color: Themes.text
                                                            font.weight: Themes.font_bold
                                                        }
                                                    }

                                                    Rectangle {
                                                        Layout.preferredWidth: 200
                                                        Layout.preferredHeight: 200
                                                        Layout.fillHeight: true
                                                        color: "transparent"
                                                        radius: Themes.rounded_sm
                                                        border.width: 1
                                                        border.color: Themes.surface0

                                                        ListView {
                                                            id: timestampListView
                                                            anchors.fill: parent
                                                            anchors.margins: Themes.m_1
                                                            clip: true
                                                            spacing: Themes.m_1

                                                            model: ListModel {
                                                                id: timestampModel
                                                                Component.onCompleted: {
                                                                    eventCreatorModal.timestampModel = timestampModel;
                                                                }
                                                            }

                                                            delegate: Rectangle {
                                                                required property int index
                                                                required property var startDate
                                                                required property var endDate
                                                                required property var startDateTime
                                                                required property var endDateTime

                                                                width: timestampListView.width
                                                                height: timestampItem.implicitHeight + Themes.m_2
                                                                color: Themes.surface0
                                                                radius: Themes.rounded_sm
                                                                
                                                                // Highlight on hover
                                                                states: State {
                                                                    name: "hovered"
                                                                    when: timestampItemMouseArea.containsMouse
                                                                    PropertyChanges {
                                                                        target: parent
                                                                        color: Themes.surface1
                                                                    }
                                                                }

                                                                RowLayout {
                                                                    id: timestampItem
                                                                    anchors.fill: parent
                                                                    anchors.margins: Themes.m_1
                                                                    spacing: Themes.m_2

                                                                    Column {
                                                                        Layout.fillWidth: true
                                                                        spacing: Themes.m_1

                                                                        CustomText {
                                                                            width: parent.width
                                                                            text: eventCreatorModal.formatTimestampDisplay({
                                                                                startDate: startDateTime,
                                                                                endDate: endDateTime
                                                                            })
                                                                            wrapMode: Text.WordWrap
                                                                            font.pointSize: Themes.text_sm
                                                                            color: Themes.text
                                                                            font.weight: Themes.font_bold
                                                                        }
                                                                        
                                                                        CustomText {
                                                                            width: parent.width
                                                                            text: {
                                                                                if (!startDateTime) return "";
                                                                                var date = new Date(startDateTime);
                                                                                var days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
                                                                                return days[date.getDay()];
                                                                            }
                                                                            font.pointSize: Themes.text_xs
                                                                            color: Themes.subtext0
                                                                        }
                                                                    }

                                                                    MouseArea {
                                                                        id: timestampItemMouseArea
                                                                        Layout.preferredWidth: Themes.w_8
                                                                        Layout.preferredHeight: Themes.h_8
                                                                        hoverEnabled: true
                                                                        cursorShape: Qt.PointingHandCursor
                                                                        onClicked: {
                                                                            eventCreatorModal.removeTimestamp(index);
                                                                        }

                                                                        Rectangle {
                                                                            anchors.fill: parent
                                                                            color: parent.containsMouse ? Qt.rgba(Themes.red.r, Themes.red.g, Themes.red.b, 0.2) : "transparent"
                                                                            radius: Themes.rounded_sm
                                                                        }

                                                                        CustomText {
                                                                            anchors.centerIn: parent
                                                                            text: "🗑️"
                                                                            font.pointSize: Themes.text_sm
                                                                        }

                                                                    }

                                                                }

                                                            }

                                                            ScrollIndicator.vertical: ScrollIndicator {
                                                            }

                                                        }

                                                    }

                                                    CustomButton {
                                                        Layout.fillWidth: true
                                                        text: eventCreatorModal.isAddingTimestamp ? "Done Adding" : "+"
                                                        onClicked: {
                                                            if (eventCreatorModal.isAddingTimestamp) {
                                                                // Exit timestamp adding mode
                                                                eventCreatorModal.isAddingTimestamp = false;
                                                                eventCreatorModal.activeDayColumn = null;
                                                                eventCreatorModal.activeDayDate = null;
                                                                if (eventCreator) {
                                                                    eventCreator.visible = false;
                                                                }
                                                            } else {
                                                                // Close modal to allow calendar interaction
                                                                eventCreatorModal.isAddingTimestamp = true;
                                                                eventCreatorModal.activeDayColumn = null;
                                                                eventCreatorModal.activeDayDate = null;
                                                                eventCreatorModal.close();
                                                            }
                                                        }
                                                    }
                                                    
                                                    CustomText {
                                                        visible: eventCreatorModal.isAddingTimestamp
                                                        Layout.fillWidth: true
                                                        text: "Click and drag on ANY day (including different days) to add timestamps"
                                                        font.pointSize: Themes.text_xs
                                                        color: Themes.lavender
                                                        wrapMode: Text.WordWrap
                                                        horizontalAlignment: Text.AlignHCenter
                                                        font.italic: true
                                                    }

                                                }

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

                            // Visual indicators for timestamps being added in the modal
                            Repeater {
                                id: timestampIndicators
                                
                                model: eventCreatorModal.timestampModel ? eventCreatorModal.timestampModel.count : 0

                                Rectangle {
                                    property int timestampIndex: index
                                    property var timestampItem: eventCreatorModal.timestampModel ? eventCreatorModal.timestampModel.get(timestampIndex) : null
                                    property var tsStartDate: timestampItem && timestampItem.startDateTime ? new Date(timestampItem.startDateTime) : null
                                    property var tsEndDate: timestampItem && timestampItem.endDateTime ? new Date(timestampItem.endDateTime) : null
                                    property bool isOnThisDay: {
                                        if (!tsStartDate || !dayDate) return false;
                                        return tsStartDate.getDate() === dayDate.getDate() && 
                                               tsStartDate.getMonth() === dayDate.getMonth() && 
                                               tsStartDate.getFullYear() === dayDate.getFullYear();
                                    }

                                    visible: isOnThisDay && eventCreatorModal.timestampModel
                                    x: Themes.m_1
                                    width: dayColumn.width - Themes.m_2
                                    y: {
                                        if (!isOnThisDay || !tsStartDate) return 0;
                                        var hour = tsStartDate.getHours() + tsStartDate.getMinutes() / 60;
                                        return (hour / 24) * dayColumn.height;
                                    }
                                    height: {
                                        if (!isOnThisDay || !tsStartDate || !tsEndDate) return 0;
                                        var startHour = tsStartDate.getHours() + tsStartDate.getMinutes() / 60;
                                        var endHour = tsEndDate.getHours() + tsEndDate.getMinutes() / 60;
                                        return ((endHour - startHour) / 24) * dayColumn.height;
                                    }
                                    color: Qt.rgba(Themes.lavender.r, Themes.lavender.g, Themes.lavender.b, 0.3)
                                    radius: Themes.rounded_sm
                                    border.width: 1
                                    border.color: Themes.lavender
                                    z: 1

                                    CustomText {
                                        anchors.centerIn: parent
                                        visible: parent.height > Themes.h_8
                                        text: {
                                            if (!parent.tsStartDate || !parent.tsEndDate) return "";
                                            var startHour = parent.tsStartDate.getHours() + parent.tsStartDate.getMinutes() / 60;
                                            var endHour = parent.tsEndDate.getHours() + parent.tsEndDate.getMinutes() / 60;
                                            return dayColumn.formatTime12Hour(startHour) + " - " + dayColumn.formatTime12Hour(endHour);
                                        }
                                        font.pointSize: Themes.text_xs
                                        color: Themes.lavender
                                    }
                                }
                            }

                            // Saved events display - show all timestamps for each event
                            Repeater {
                                model: dayColumn.eventsList

                                // For each event, display all its timestamps
                                Repeater {
                                    id: eventTimestampsRepeater
                                    
                                    property var parentEvent: modelData
                                    
                                    // Filter timestamps to only show ones for this day
                                    // This ensures each day only shows its own timestamps, not all timestamps
                                    property var filteredTimestamps: {
                                        if (!parentEvent || !parentEvent.timestampsAsVariantList) return [];
                                        var tsList = parentEvent.timestampsAsVariantList();
                                        if (!tsList) return [];
                                        
                                        var filtered = [];
                                        var formattedTargetDate = Qt.formatDate(dayDate, "yyyy-MM-dd");
                                        
                                        for (var i = 0; i < tsList.length; i++) {
                                            var ts = tsList[i];
                                            if (!ts) continue;
                                            
                                            // Get the date from the timestamp
                                            var tsDate = null;
                                            if (ts.startDateMs !== undefined) {
                                                tsDate = new Date(ts.startDateMs);
                                            } else if (ts.startDateStr) {
                                                tsDate = new Date(ts.startDateStr);
                                            } else if (ts.startDate) {
                                                var qdt = ts.startDate;
                                                if (qdt && typeof qdt.getTime === 'function') {
                                                    tsDate = qdt;
                                                } else if (qdt && typeof qdt.toMSecsSinceEpoch === 'function') {
                                                    tsDate = new Date(qdt.toMSecsSinceEpoch());
                                                } else if (typeof qdt === 'string') {
                                                    tsDate = new Date(qdt);
                                                }
                                            }
                                            
                                            // Check if this timestamp is for the current day
                                            if (tsDate && tsDate.getTime) {
                                                var formattedTsDate = Qt.formatDate(tsDate, "yyyy-MM-dd");
                                                if (formattedTsDate === formattedTargetDate) {
                                                    filtered.push(ts);
                                                }
                                            }
                                        }
                                        
                                        return filtered;
                                    }
                                    
                                    // Only show this Repeater if there are timestamps for this day
                                    model: filteredTimestamps.length
                                    visible: filteredTimestamps.length > 0

                                    Rectangle {
                                        id: savedEvent

                                        property var event: eventTimestampsRepeater.parentEvent
                                        property var timestamp: {
                                            // Use the filtered timestamps list (already filtered to this day)
                                            var filtered = eventTimestampsRepeater.filteredTimestamps;
                                            if (filtered && filtered[index] !== undefined) {
                                                return filtered[index];
                                            }
                                            return null;
                                        }
                                        property var tsStartDate: {
                                            if (!timestamp) return null;
                                            // Try multiple ways to get the date
                                            // 1. Try milliseconds (most reliable)
                                            if (timestamp.startDateMs !== undefined) {
                                                return new Date(timestamp.startDateMs);
                                            }
                                            // 2. Try string
                                            if (timestamp.startDateStr) {
                                                return new Date(timestamp.startDateStr);
                                            }
                                            // 3. Try QDateTime object
                                            if (timestamp.startDate) {
                                                var qdt = timestamp.startDate;
                                                if (qdt && typeof qdt.getTime === 'function') {
                                                    return qdt;
                                                }
                                                if (qdt && typeof qdt.toMSecsSinceEpoch === 'function') {
                                                    return new Date(qdt.toMSecsSinceEpoch());
                                                }
                                                if (typeof qdt === 'string') {
                                                    return new Date(qdt);
                                                }
                                            }
                                            return null;
                                        }
                                        property var tsEndDate: {
                                            if (!timestamp) return null;
                                            // Try multiple ways to get the date
                                            // 1. Try milliseconds (most reliable)
                                            if (timestamp.endDateMs !== undefined) {
                                                return new Date(timestamp.endDateMs);
                                            }
                                            // 2. Try string
                                            if (timestamp.endDateStr) {
                                                return new Date(timestamp.endDateStr);
                                            }
                                            // 3. Try QDateTime object
                                            if (timestamp.endDate) {
                                                var qdt = timestamp.endDate;
                                                if (qdt && typeof qdt.getTime === 'function') {
                                                    return qdt;
                                                }
                                                if (qdt && typeof qdt.toMSecsSinceEpoch === 'function') {
                                                    return new Date(qdt.toMSecsSinceEpoch());
                                                }
                                                if (typeof qdt === 'string') {
                                                    return new Date(qdt);
                                                }
                                            }
                                            return null;
                                        }
                                        property int eventIndexInAll: calendarController.indexOfEvent(event)
                                        property real hourHeight: Math.max(Themes.h_12, scrollView.height / 24)

                                        // Timestamps are already filtered to this day, so always visible if timestamp exists
                                        visible: timestamp && tsStartDate && tsEndDate
                                        x: Themes.m_1
                                        width: dayColumn.width - Themes.m_2
                                        y: {
                                            if (!tsStartDate) return 0;
                                            var hour = tsStartDate.getHours() + tsStartDate.getMinutes() / 60;
                                            return (hour / 24) * dayColumn.height;
                                        }
                                        height: {
                                            if (!tsStartDate || !tsEndDate) return 0;
                                            var startHour = tsStartDate.getHours() + tsStartDate.getMinutes() / 60;
                                            var endHour = tsEndDate.getHours() + tsEndDate.getMinutes() / 60;
                                            return ((endHour - startHour) / 24) * dayColumn.height;
                                        }
                                        color: week.getCategoryColour(event.categoryId)
                                        opacity: week.selectedEvent === event ? 1.0 : 0.85
                                        radius: Themes.rounded_sm
                                        border.width: week.selectedEvent === event ? 2 : 1
                                        border.color: week.selectedEvent === event ? Themes.lavender : week.getCategoryBorderColour(event.categoryId)

                                    MouseArea {
                                        anchors.fill: parent
                                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                                        onClicked: (mouse) => {
                                            if (mouse.button === Qt.LeftButton) {
                                                // Set this event as selected to highlight all its timestamps
                                                var eventIndex = calendarController.indexOfEvent(event);
                                                week.selectedEventIndex = eventIndex;
                                                week.selectedEvent = event;
                                                // Open edit modal
                                                eventEditorModal.loadEvent(event);
                                                eventEditorModal.open();
                                            } else if (mouse.button === Qt.RightButton) {
                                                // Show context menu
                                                contextMenu.eventToDelete = event;
                                                contextMenu.popup();
                                            }
                                        }
                                    }
                                    
                                    // Highlight border when this event is selected
                                    Rectangle {
                                        anchors.fill: parent
                                        anchors.margins: -2
                                        color: "transparent"
                                        border.width: 2
                                        border.color: Themes.lavender
                                        radius: Themes.rounded_sm
                                        visible: week.isEventSelected(event)
                                        z: 1
                                    }

                                    Column {
                                        anchors.fill: parent
                                        anchors.margins: Themes.m_1
                                        spacing: Themes.m_1

                                        CustomText {
                                            visible: event.categoryId && week.getCategoryName(event.categoryId) !== ""
                                            width: parent.width
                                            text: week.getCategoryName(event.categoryId)
                                            elide: Text.ElideRight
                                            color: Themes.base
                                            font.pointSize: Themes.text_xs
                                            font.capitalization: Font.AllUppercase
                                            opacity: 0.8
                                        }

                                        CustomText {
                                            width: parent.width
                                            text: {
                                                var title = event.title;
                                                // Show total timestamp count if event has multiple timestamps
                                                if (event.timestampsAsVariantList) {
                                                    var tsCount = event.timestampsAsVariantList().length;
                                                    if (tsCount > 1) {
                                                        return title + " (" + tsCount + " times)";
                                                    }
                                                }
                                                return title;
                                            }
                                            elide: Text.ElideRight
                                            color: Themes.base
                                            font.pointSize: Themes.text_sm
                                            font.weight: Themes.font_bold
                                        }

                                        CustomText {
                                            width: parent.width
                                            text: {
                                                if (tsStartDate && tsEndDate) {
                                                    var startHour = tsStartDate.getHours() + tsStartDate.getMinutes() / 60;
                                                    var endHour = tsEndDate.getHours() + tsEndDate.getMinutes() / 60;
                                                    return formatTime12Hour(startHour) + " - " + formatTime12Hour(endHour);
                                                }
                                                // Fallback to event's startHour/endHour for backward compatibility
                                                return formatTime12Hour(event.startHour) + " - " + formatTime12Hour(event.endHour);
                                            }
                                            elide: Text.ElideRight
                                            color: Themes.base
                                            font.pointSize: Themes.text_xs
                                        }

                                        CustomText {
                                            visible: event.location !== ""
                                            width: parent.width
                                            text: event.location
                                            elide: Text.ElideRight
                                            color: Themes.base
                                            font.pointSize: Themes.text_xs
                                        }

                                    }

                                }

                            }

                            }

                            // Context menu for delete
                            Menu {
                                id: contextMenu

                                property var eventToDelete: null

                                MenuItem {
                                    text: "Delete Event"
                                    onTriggered: {
                                        if (contextMenu.eventToDelete) {
                                            calendarController.removeEvent(contextMenu.eventToDelete);
                                            contextMenu.eventToDelete = null;
                                        }
                                    }
                                }

                            }

                            // Event editor modal
                            Modal {
                                id: eventEditorModal

                                property int currentEventIndex: -1
                                property var currentEvent: null
                                property var editTitleField
                                property var editLocationField
                                property var editDueDateField
                                property var editNotesField
                                property string selectedCategoryId: ""

                                function loadEvent(event) {
                                    currentEvent = event;
                                    currentEventIndex = calendarController.indexOfEvent(event);
                                    // Set the selected event to highlight all its timestamps
                                    week.selectedEvent = event;
                                    editTitleField.text = event.title;
                                    editLocationField.text = event.location || "";
                                    editDueDateField.text = event.dueDate || "";
                                    editNotesField.text = event.description || "";
                                    selectedCategoryId = event.categoryId || week.getDefaultCategoryId();
                                    ensureSelectedCategory();
                                }
                                
                                onClosed: {
                                    // Clear selection when modal closes (optional - comment out if you want selection to persist)
                                    // week.selectedEvent = null;
                                }

                                function updateEvent() {
                                    if (!currentEvent)
                                        return ;

                                    var newTitle = editTitleField.text || "Untitled Event";
                                    currentEvent.title = newTitle;
                                    currentEvent.location = editLocationField.text;
                                    currentEvent.dueDate = editDueDateField.text;
                                    currentEvent.description = editNotesField.text;
                                    ensureSelectedCategory();
                                    var selectedCategory = week.getCategoryById(selectedCategoryId);
                                    currentEvent.categoryId = selectedCategory ? week.categoryIdentifier(selectedCategory) : "";
                                    currentEvent.categoryName = selectedCategory && selectedCategory.title ? selectedCategory.title : "";
                                    eventEditorModal.close();
                                }

                                function ensureSelectedCategory() {
                                    if (!week.isCategoryInList(selectedCategoryId))
                                        selectedCategoryId = week.getDefaultCategoryId();

                                }

                                width: parent ? parent.width : 0
                                height: parent ? parent.height : 0
                                // IMPORTANT: disable the default white popup background
                                background: null

                                Connections {
                                    function onCalendarCategoriesChanged() {
                                        ensureSelectedCategory();
                                    }

                                    target: week
                                }

                                // FULL SCREEN DIM BACKGROUND — no bleed-through, no grey bars
                                Rectangle {
                                    id: editorDimmer

                                    anchors.fill: parent
                                    color: Themes.base
                                    opacity: 0.4
                                    z: 9998
                                }

                                // the actual popup card
                                DialogCard {
                                    id: editorDialogCard

                                    contentImplicitHeight: editContentRow.implicitHeight

                                    RowLayout {
                                        id: editContentRow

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
                                                    id: editTaskNameField

                                                    width: parent.width
                                                    placeholderText: qsTr("Assignment 1")
                                                    font.family: Themes.defaultFont
                                                    font.pointSize: Themes.text_base
                                                    color: Themes.lavender
                                                    padding: Themes.p_2
                                                    placeholderTextColor: Themes.subtext0
                                                    Component.onCompleted: {
                                                        eventEditorModal.editTitleField = editTaskNameField;
                                                    }

                                                    background: Rectangle {
                                                        radius: Themes.rounded_sm
                                                        border.color: Themes.surface0
                                                        color: "transparent"
                                                    }

                                                }

                                            }

                                            // location
                                            Column {
                                                Layout.fillWidth: true
                                                spacing: Themes.m_2

                                                Label {
                                                    width: parent.width
                                                    text: qsTr("Location")
                                                    font.family: Themes.defaultFont
                                                    font.pointSize: Themes.text_base
                                                    color: Themes.text
                                                    font.weight: Themes.font_bold
                                                }

                                                TextField {
                                                    id: editLocationField

                                                    width: parent.width
                                                    placeholderText: qsTr("Add location")
                                                    font.family: Themes.defaultFont
                                                    font.pointSize: Themes.text_base
                                                    color: Themes.lavender
                                                    padding: Themes.p_2
                                                    placeholderTextColor: Themes.subtext0
                                                    Component.onCompleted: {
                                                        eventEditorModal.editLocationField = editLocationField;
                                                    }

                                                    background: Rectangle {
                                                        radius: Themes.rounded_sm
                                                        border.color: Themes.surface0
                                                        color: "transparent"
                                                    }

                                                }

                                            }

                                            Column {
                                                Layout.fillWidth: true
                                                spacing: Themes.m_2

                                                Label {
                                                    width: parent.width
                                                    text: qsTr("Category")
                                                    font.family: Themes.defaultFont
                                                    font.pointSize: Themes.text_base
                                                    color: Themes.text
                                                    font.weight: Themes.font_bold
                                                }

                                                ComboBox {
                                                    id: editCategoryCombo

                                                    Layout.fillWidth: true
                                                    model: week.calendarCategories
                                                    textRole: "title"
                                                    enabled: count > 0
                                                    currentIndex: week.indexForCategoryId(eventEditorModal.selectedCategoryId)
                                                    displayText: count === 0 ? qsTr("No categories available") : currentText
                                                    onActivated: {
                                                        var category = week.getCategoryByIndex(currentIndex);
                                                        if (category)
                                                            eventEditorModal.selectedCategoryId = week.categoryIdentifier(category);
                                                        else
                                                            eventEditorModal.selectedCategoryId = "";
                                                    }
                                                }

                                            }

                                            // due date
                                            Column {
                                                Layout.fillWidth: true
                                                spacing: Themes.m_2

                                                Label {
                                                    width: parent.width
                                                    text: qsTr("Due Date")
                                                    font.family: Themes.defaultFont
                                                    font.pointSize: Themes.text_base
                                                    color: Themes.text
                                                    font.weight: Themes.font_bold
                                                }

                                                TextField {
                                                    id: editDueDateField

                                                    width: parent.width
                                                    placeholderText: Qt.formatDate(dayColumn.dayDate, "MMM dd, yyyy")
                                                    font.family: Themes.defaultFont
                                                    font.pointSize: Themes.text_base
                                                    color: Themes.lavender
                                                    padding: Themes.p_2
                                                    placeholderTextColor: Themes.subtext0
                                                    Component.onCompleted: {
                                                        eventEditorModal.editDueDateField = editDueDateField;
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
                                                id: editNotesField

                                                wrapMode: Text.WordWrap
                                                Layout.fillWidth: true
                                                Layout.preferredHeight: 100
                                                placeholderText: qsTr("Notes(optional)")
                                                font.family: Themes.defaultFont
                                                font.pointSize: Themes.text_base
                                                color: Themes.lavender
                                                padding: Themes.p_2
                                                placeholderTextColor: Themes.subtext0
                                                Component.onCompleted: {
                                                    eventEditorModal.editNotesField = editNotesField;
                                                }

                                                background: Rectangle {
                                                    radius: Themes.rounded_sm
                                                    border.color: Themes.surface0
                                                    color: "transparent"
                                                }

                                            }
                                            
                                            // Timestamps display (read-only in editor)
                                            Column {
                                                Layout.fillWidth: true
                                                spacing: Themes.m_2
                                                
                                                Label {
                                                    width: parent.width
                                                    text: qsTr("Timestamps") + (eventEditorModal.currentEvent && eventEditorModal.currentEvent.timestampsAsVariantList ? " (" + eventEditorModal.currentEvent.timestampsAsVariantList().length + ")" : "")
                                                    font.family: Themes.defaultFont
                                                    font.pointSize: Themes.text_base
                                                    color: Themes.text
                                                    font.weight: Themes.font_bold
                                                }
                                                
                                                Rectangle {
                                                    width: parent.width
                                                    height: 150
                                                    color: "transparent"
                                                    radius: Themes.rounded_sm
                                                    border.width: 1
                                                    border.color: Themes.surface0
                                                    
                                                    ListView {
                                                        anchors.fill: parent
                                                        anchors.margins: Themes.m_1
                                                        clip: true
                                                        spacing: Themes.m_1
                                                        
                                                        model: {
                                                            if (!eventEditorModal.currentEvent || !eventEditorModal.currentEvent.timestampsAsVariantList) return 0;
                                                            var tsList = eventEditorModal.currentEvent.timestampsAsVariantList();
                                                            return tsList ? tsList.length : 0;
                                                        }
                                                        
                                                        delegate: Rectangle {
                                                            width: parent.width
                                                            height: timestampItem.implicitHeight + Themes.m_2
                                                            color: Themes.surface0
                                                            radius: Themes.rounded_sm
                                                            
                                                            RowLayout {
                                                                id: timestampItem
                                                                anchors.fill: parent
                                                                anchors.margins: Themes.m_1
                                                                spacing: Themes.m_2
                                                                
                                                                Column {
                                                                    Layout.fillWidth: true
                                                                    spacing: Themes.m_1
                                                                    
                                                                    CustomText {
                                                                        width: parent.width
                                                                        text: {
                                                                            var ts = eventEditorModal.currentEvent.timestampsAsVariantList()[index];
                                                                            if (!ts) return "";
                                                                            
                                                                            // Format the timestamp display
                                                                            var startDate = ts.startDateMs ? new Date(ts.startDateMs) : (ts.startDateStr ? new Date(ts.startDateStr) : null);
                                                                            var endDate = ts.endDateMs ? new Date(ts.endDateMs) : (ts.endDateStr ? new Date(ts.endDateStr) : null);
                                                                            
                                                                            if (!startDate || !endDate) return "";
                                                                            
                                                                            var months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
                                                                            var startMonth = months[startDate.getMonth()];
                                                                            var startDay = startDate.getDate();
                                                                            
                                                                            var startHour = startDate.getHours();
                                                                            var startMin = startDate.getMinutes();
                                                                            var startMinStr = startMin < 10 ? "0" + startMin : startMin.toString();
                                                                            var startPeriod = startHour < 12 ? "AM" : "PM";
                                                                            var startHour12 = startHour === 0 ? 12 : (startHour > 12 ? startHour - 12 : startHour);
                                                                            
                                                                            var endHour = endDate.getHours();
                                                                            var endMin = endDate.getMinutes();
                                                                            var endMinStr = endMin < 10 ? "0" + endMin : endMin.toString();
                                                                            var endPeriod = endHour < 12 ? "AM" : "PM";
                                                                            var endHour12 = endHour === 0 ? 12 : (endHour > 12 ? endHour - 12 : endHour);
                                                                            
                                                                            return startMonth + " " + startDay + ", " + startHour12 + ":" + startMinStr + " " + startPeriod + " - " + endHour12 + ":" + endMinStr + " " + endPeriod;
                                                                        }
                                                                        wrapMode: Text.WordWrap
                                                                        font.pointSize: Themes.text_sm
                                                                        color: Themes.text
                                                                        font.weight: Themes.font_bold
                                                                    }
                                                                }
                                                            }
                                                        }
                                                        
                                                        ScrollIndicator.vertical: ScrollIndicator {
                                                        }
                                                    }
                                                }
                                            }

                                            RowLayout {
                                                Item {
                                                    Layout.fillWidth: true
                                                }

                                                CustomButton {
                                                    text: "Delete"
                                                    onClicked: {
                                                        if (eventEditorModal.currentEvent) {
                                                            calendarController.removeEvent(eventEditorModal.currentEvent);
                                                            eventEditorModal.currentEvent = null;
                                                            eventEditorModal.close();
                                                        }
                                                    }

                                                    background: Rectangle {
                                                        color: parent.hovered ? Themes.red : Qt.rgba(Themes.red.r, Themes.red.g, Themes.red.b, 0.8)
                                                        radius: Themes.rounded_sm
                                                    }

                                                }

                                                CustomButton {
                                                    text: "Update"
                                                    onClicked: {
                                                        eventEditorModal.updateEvent();
                                                    }
                                                }

                                            }

                                        }

                                    }

                                }

                            }

                            // time arm
                            Rectangle {
                                property date currentTime: new Date()
                                property real hourHeight: Math.max(Themes.h_12, scrollView.height / 24)

                                visible: dayColumn.isToday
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
