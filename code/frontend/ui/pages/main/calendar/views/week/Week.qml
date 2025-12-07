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
                                return getEventsForDate(dayDate);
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
                                for (var i = 0; i < calendarController.eventCount(); i++) {
                                    var evt = calendarController.eventAt(i);
                                    if (!evt)
                                        continue;

                                    var evtDate = evt.date;
                                    if (!evtDate)
                                        continue;

                                    var formattedEventDate = Qt.formatDate(evtDate, "yyyy-MM-dd");
                                    if (formattedEventDate === formattedTargetDate) {
                                        if (evt.categoryId && !week.isCategoryEnabled(evt.categoryId))
                                            continue;

                                        result.push(evt);
                                    }
                                }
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

                            function dateWithHour(baseDate, hourValue) {
                                var result = new Date(baseDate);
                                var hours = Math.floor(hourValue);
                                var minutes = Math.round((hourValue - hours) * 60);
                                result.setHours(hours);
                                result.setMinutes(minutes);
                                result.setSeconds(0);
                                result.setMilliseconds(0);
                                return result;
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

                                    property var eventTitleField
                                    property var eventLocationField
                                    property var eventDueDateField
                                    property var eventNotesField
                                    property string selectedCategoryId: week.getDefaultCategoryId()

                                    function ensureSelectedCategory() {
                                        if (!week.isCategoryInList(selectedCategoryId))
                                            selectedCategoryId = week.getDefaultCategoryId();

                                    }

                                    function saveEvent() {
                                        var selectedCategory = week.getCategoryById(selectedCategoryId);
                                        var categoryId = selectedCategory ? week.categoryIdentifier(selectedCategory) : "";
                                        var categoryName = selectedCategory && selectedCategory.title ? selectedCategory.title : "";
                                        var title = eventTitleField.text || "Untitled Event";
                                        var location = eventLocationField.text;
                                        var notes = eventNotesField.text;
                                        var startDateTime = dayColumn.dateWithHour(dayColumn.dayDate, eventCreator.startTime);
                                        var endDateTime = dayColumn.dateWithHour(dayColumn.dayDate, eventCreator.endTime);
                                        calendarController.addEvent(title, notes, location, startDateTime, endDateTime, categoryId, categoryName, eventDueDateField.text);
                                        eventCreatorModal.close();
                                        eventTitleField.text = "";
                                        eventLocationField.text = "";
                                        eventDueDateField.text = Qt.formatDate(dayColumn.dayDate, "MMM dd, yyyy");
                                        eventNotesField.text = "";
                                        selectedCategoryId = week.getDefaultCategoryId();
                                    }

                                    parent: Overlay.overlay
                                    width: parent ? parent.width : 0
                                    height: parent ? parent.height : 0
                                    onClosed: {
                                        eventCreator.visible = false;
                                        selectedCategoryId = week.getDefaultCategoryId();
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
                                            onClicked: eventCreatorModal.close()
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
                                                            onClicked: eventCreatorModal.close()
                                                        }

                                                        CustomButton {
                                                            text: "Save"
                                                            onClicked: eventCreatorModal.saveEvent()
                                                        }

                                                    }

                                                }

                                                // RIGHT COLUMN ---------------------------------------------------
                                                ColumnLayout {
                                                    Rectangle {
                                                        Layout.preferredWidth: 150
                                                        Layout.preferredHeight: 200
                                                        color: "transparent"
                                                        radius: Themes.rounded_sm
                                                        border.width: 1
                                                        border.color: Themes.surface0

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

                                    }

                                }

                                Behavior on height {
                                    NumberAnimation {
                                        duration: Themes.duration_75
                                        easing.type: Easing.OutQuad
                                    }

                                }

                            }

                            // Saved events display
                            Repeater {
                                model: dayColumn.eventsList

                                Rectangle {
                                    id: savedEvent

                                    property var event: modelData
                                    property int eventIndexInAll: calendarController.indexOfEvent(event)
                                    property real hourHeight: Math.max(Themes.h_12, scrollView.height / 24)

                                    x: Themes.m_1
                                    width: dayColumn.width - Themes.m_2
                                    y: (event.startHour / 24) * dayColumn.height
                                    height: ((event.endHour - event.startHour) / 24) * dayColumn.height
                                    color: week.getCategoryColour(event.categoryId)
                                    opacity: 0.85
                                    radius: Themes.rounded_sm
                                    border.width: 1
                                    border.color: week.getCategoryBorderColour(event.categoryId)

                                    MouseArea {
                                        anchors.fill: parent
                                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                                        onClicked: (mouse) => {
                                            if (mouse.button === Qt.LeftButton) {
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
                                            text: event.title
                                            elide: Text.ElideRight
                                            color: Themes.base
                                            font.pointSize: Themes.text_sm
                                            font.weight: Themes.font_bold
                                        }

                                        CustomText {
                                            width: parent.width
                                            text: formatTime12Hour(event.startHour) + " - " + formatTime12Hour(event.endHour)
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
                                    editTitleField.text = event.title;
                                    editLocationField.text = event.location || "";
                                    editDueDateField.text = event.dueDate || "";
                                    editNotesField.text = event.description || "";
                                    selectedCategoryId = event.categoryId || week.getDefaultCategoryId();
                                    ensureSelectedCategory();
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
                                                Layout.fillHeight: true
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
