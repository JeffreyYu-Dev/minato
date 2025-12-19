import Minato 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

ColumnLayout {
    id: day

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

    signal weekClicked(var date)
    signal monthClicked(var date)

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

        function getDayName(day) {
            var days = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"];
            return days[day];
        }

        Layout.fillWidth: true
        spacing: 0

        // Spacer to align with hour labels column below
        Item {
            Layout.preferredWidth: Themes.w_12
            Layout.fillHeight: true
        }

        // Centered day display (no navigation buttons)
        MouseArea {
            Layout.fillWidth: true
            Layout.preferredHeight: Themes.h_12
            Layout.alignment: Qt.AlignHCenter
            onClicked: {
                day.weekClicked(day.displayedDate);
            }
            cursorShape: Qt.PointingHandCursor

            Column {
                anchors.centerIn: parent
                spacing: Themes.m_1

                CustomText {
                    text: header.getDayName(day.displayedDate.getDay())
                    color: Themes.text
                    anchors.horizontalCenter: parent.horizontalCenter
                    horizontalAlignment: Text.AlignHCenter

                    font {
                        pointSize: Themes.text_sm
                    }

                }

                CustomText {
                    text: header.getMonth(day.displayedDate.getMonth()) + " " + day.displayedDate.getDate() + ", " + day.displayedDate.getFullYear()
                    color: Themes.lavender
                    anchors.horizontalCenter: parent.horizontalCenter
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

        }

        // Spacer
        Item {
            Layout.preferredWidth: Themes.w_12
            Layout.fillHeight: true
        }

    }

    ScrollView {
        id: scrollView

        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true

        Flickable {
            id: flickable

            property bool hasScrolledToCurrentTime: false

            function scrollToCurrentTime() {
                if (hasScrolledToCurrentTime)
                    return ;

                var now = new Date();
                var today = new Date(now.getFullYear(), now.getMonth(), now.getDate());
                var displayedDay = new Date(day.displayedDate.getFullYear(), day.displayedDate.getMonth(), day.displayedDate.getDate());
                // Only scroll to current time if we're viewing today
                if (today.getTime() === displayedDay.getTime()) {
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
                // Use Qt.callLater to ensure the view is fully laid out before scrolling
                Qt.callLater(scrollToCurrentTime);
            }
            onContentHeightChanged: {
                // Recalculate scroll position if content height changes
                if (!hasScrolledToCurrentTime)
                    Qt.callLater(scrollToCurrentTime);

            }

            Connections {
                function onDisplayedDateChanged() {
                    // Reset scroll flag when date changes, so we can scroll again if viewing today
                    flickable.hasScrolledToCurrentTime = false;
                    Qt.callLater(flickable.scrollToCurrentTime);
                }

                target: day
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

                MouseArea {
                    id: dayColumn

                    property var events: []
                    property var dayDate: {
                        // Normalize to just the date part (no time)
                        var d = day.displayedDate;
                        return new Date(d.getFullYear(), d.getMonth(), d.getDate());
                    }
                    property bool isToday: {
                        var today = new Date();
                        return dayDate.getDate() === today.getDate() && dayDate.getMonth() === today.getMonth() && dayDate.getFullYear() === today.getFullYear();
                    }
                    property var eventsList: {
                        // Recalculate when events, displayedDate or categories change
                        calendarController.events;
                        day.displayedDate;
                        day.calendarCategories;
                        return getEventsForDate(dayDate);
                    }

                    function getEventsForDate(date) {
                        var result = [];
                        // Normalize the target date to just the date part (no time)
                        var targetDate = new Date(date.getFullYear(), date.getMonth(), date.getDate());
                        var formattedTargetDate = Qt.formatDate(targetDate, "yyyy-MM-dd");
                        for (var i = 0; i < calendarController.eventCount(); i++) {
                            var evt = calendarController.eventAt(i);
                            if (!evt)
                                continue;

                            var evtDate = evt.date;
                            if (!evtDate)
                                continue;

                            // Normalize event date for comparison
                            var eventDateObj = evtDate;
                            // If evtDate is a QDate, convert it to a comparable format
                            var formattedEventDate = Qt.formatDate(eventDateObj, "yyyy-MM-dd");
                            if (formattedEventDate === formattedTargetDate) {
                                if (evt.categoryId && !day.isCategoryEnabled(evt.categoryId))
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

                    Layout.fillHeight: true
                    Layout.fillWidth: true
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
                                    anchors.right: parent.left
                                }

                            }

                        }

                    }

                    // Event creator preview
                    Rectangle {
                        id: eventCreator

                        property real startTime: 0
                        property real endTime: 0

                        x: 0
                        y: 0
                        width: parent.width
                        height: 0
                        color: Themes.lavender
                        opacity: 0.5
                        visible: false
                        radius: Themes.rounded_sm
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
                            color: day.getCategoryColour(event.categoryId)
                            opacity: day.selectedEvent === event ? 1.0 : 0.85
                            radius: Themes.rounded_sm
                            border.width: day.selectedEvent === event ? 2 : 1
                            border.color: day.selectedEvent === event ? Themes.lavender : day.getCategoryBorderColour(event.categoryId)

                            MouseArea {
                                anchors.fill: parent
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                onClicked: (mouse) => {
                                    if (mouse.button === Qt.LeftButton) {
                                        // Set this event as selected to highlight all its timestamps
                                        var eventIndex = calendarController.indexOfEvent(event);
                                        day.selectedEventIndex = eventIndex;
                                        day.selectedEvent = event;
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
                                    visible: event.categoryId && day.getCategoryName(event.categoryId) !== ""
                                    width: parent.width
                                    text: day.getCategoryName(event.categoryId)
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
                                    text: dayColumn.formatTime12Hour(event.startHour) + " - " + dayColumn.formatTime12Hour(event.endHour)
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

                    // Time indicator (red bar) - only show for today
                    Rectangle {
                        property date currentTime: new Date()
                        property real hourHeight: Math.max(Themes.h_12, scrollView.height / 24)

                        visible: dayColumn.isToday
                        width: dayColumn.width
                        height: Themes.h_1 / 2
                        radius: Themes.rounded_sm
                        color: Themes.rosewater
                        z: 10
                        y: {
                            var hours = currentTime.getHours();
                            var minutes = currentTime.getMinutes();
                            var y = (hours + minutes / 60) * hourHeight;
                            return y;
                        }

                        Timer {
                            interval: 60000
                            running: dayColumn.isToday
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

        // Event creator modal (similar to Week view)
        Modal {
            id: eventCreatorModal

            property var eventTitleField
            property var eventLocationField
            property var eventDueDateField
            property var eventNotesField
            property string selectedCategoryId: day.getDefaultCategoryId()

            function ensureSelectedCategory() {
                if (!day.isCategoryInList(selectedCategoryId))
                    selectedCategoryId = day.getDefaultCategoryId();

            }

            function saveEvent() {
                var selectedCategory = day.getCategoryById(selectedCategoryId);
                var categoryId = selectedCategory ? day.categoryIdentifier(selectedCategory) : "";
                var categoryName = selectedCategory && selectedCategory.title ? selectedCategory.title : "";
                var title = eventTitleField.text || "Untitled Event";
                var location = eventLocationField.text;
                var notes = eventNotesField.text;
                var startDateTime = dayColumn.dateWithHour(dayColumn.dayDate, eventCreator.startTime);
                var endDateTime = dayColumn.dateWithHour(dayColumn.dayDate, eventCreator.endTime);
                calendarController.addEvent(title, notes, location, startDateTime, endDateTime, categoryId, categoryName, eventDueDateField.text);
                eventCreator.visible = false;
                eventCreatorModal.close();
                eventTitleField.text = "";
                eventLocationField.text = "";
                eventDueDateField.text = Qt.formatDate(dayColumn.dayDate, "MMM dd, yyyy");
                eventNotesField.text = "";
                selectedCategoryId = day.getDefaultCategoryId();
            }

            parent: Overlay.overlay
            width: parent ? parent.width : 0
            height: parent ? parent.height : 0
            onClosed: {
                eventCreator.visible = false;
                selectedCategoryId = day.getDefaultCategoryId();
            }
            Component.onCompleted: ensureSelectedCategory()

            Connections {
                function onCalendarCategoriesChanged() {
                    ensureSelectedCategory();
                }

                target: day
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
                                    model: day.calendarCategories
                                    textRole: "title"
                                    enabled: count > 0
                                    currentIndex: day.indexForCategoryId(eventCreatorModal.selectedCategoryId)
                                    displayText: count === 0 ? qsTr("No categories available") : currentText
                                    font.family: Themes.defaultFont
                                    font.pointSize: Themes.text_base
                                    onActivated: {
                                        var category = day.getCategoryByIndex(currentIndex);
                                        if (category)
                                            eventCreatorModal.selectedCategoryId = day.categoryIdentifier(category);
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
                day.selectedEvent = event;
                editTitleField.text = event.title;
                editLocationField.text = event.location || "";
                editDueDateField.text = event.dueDate || "";
                editNotesField.text = event.description || "";
                selectedCategoryId = event.categoryId || day.getDefaultCategoryId();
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
                var selectedCategory = day.getCategoryById(selectedCategoryId);
                currentEvent.categoryId = selectedCategory ? day.categoryIdentifier(selectedCategory) : "";
                currentEvent.categoryName = selectedCategory && selectedCategory.title ? selectedCategory.title : "";
                eventEditorModal.close();
            }

            function ensureSelectedCategory() {
                if (!day.isCategoryInList(selectedCategoryId))
                    selectedCategoryId = day.getDefaultCategoryId();

            }
            
            onClosed: {
                // Clear selection when modal closes (optional - comment out if you want selection to persist)
                // day.selectedEvent = null;
            }

            parent: Overlay.overlay
            width: parent ? parent.width : 0
            height: parent ? parent.height : 0
            background: null

            Connections {
                function onCalendarCategoriesChanged() {
                    ensureSelectedCategory();
                }

                target: day
            }

            // FULL SCREEN DIM BACKGROUND
            Rectangle {
                id: editorDimmer

                anchors.fill: parent
                color: Themes.base
                opacity: 0.4
                z: 9998

                MouseArea {
                    anchors.fill: parent
                    onClicked: eventEditorModal.close()
                    z: 0
                }

            }

            // the actual popup card
            DialogCard {
                id: editorDialogCard

                anchors.centerIn: parent
                maximumWidth: 900
                contentImplicitHeight: editContentRow.implicitHeight
                z: 9999

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton
                    onClicked: (mouse) => {
                        mouse.accepted = true;
                    }
                }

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
                                id: editCategoryCombo

                                Layout.fillWidth: true
                                model: day.calendarCategories
                                textRole: "title"
                                enabled: count > 0
                                currentIndex: day.indexForCategoryId(eventEditorModal.selectedCategoryId)
                                displayText: count === 0 ? qsTr("No categories available") : currentText
                                font.family: Themes.defaultFont
                                font.pointSize: Themes.text_base
                                onActivated: {
                                    var category = day.getCategoryByIndex(currentIndex);
                                    if (category)
                                        eventEditorModal.selectedCategoryId = day.categoryIdentifier(category);
                                    else
                                        eventEditorModal.selectedCategoryId = "";
                                }

                                background: Rectangle {
                                    radius: Themes.rounded_sm
                                    border.color: Themes.surface0
                                    color: Themes.surface0
                                }

                                contentItem: Text {
                                    text: editCategoryCombo.displayText
                                    font: editCategoryCombo.font
                                    color: Themes.lavender
                                    verticalAlignment: Text.AlignVCenter
                                    leftPadding: Themes.p_2
                                }

                                popup: Popup {
                                    y: editCategoryCombo.height - 1
                                    width: editCategoryCombo.width
                                    implicitHeight: contentItem.implicitHeight
                                    padding: 1

                                    contentItem: ListView {
                                        clip: true
                                        implicitHeight: contentHeight
                                        model: editCategoryCombo.popup.visible ? editCategoryCombo.delegateModel : null
                                        currentIndex: editCategoryCombo.highlightedIndex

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
                                    width: editCategoryCombo.width
                                    text: model[editCategoryCombo.textRole]
                                    font: editCategoryCombo.font
                                    highlighted: editCategoryCombo.highlightedIndex === index

                                    background: Rectangle {
                                        color: parent.highlighted ? Themes.surface1 : "transparent"
                                    }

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

    }

}
