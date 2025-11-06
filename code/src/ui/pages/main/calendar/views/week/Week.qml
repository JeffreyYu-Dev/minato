import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

ColumnLayout {
    id: week

    property var displayedDate: new Date()

    signal monthClicked(var date)

    spacing: 0

    anchors {
        fill: parent
        margins: Themes.m_2
        leftMargin: 0
    }

    RowLayout {
        id: header

        function getMonth(month) {
            var months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
            return months[month];
        }

        Layout.fillWidth: true

        Item {
            Layout.preferredWidth: Themes.w_12
            Layout.fillHeight: true

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    // Pass the current date from the week view
                    week.monthClicked(weekDayHeader.currentDate);
                }
                cursorShape: Qt.PointingHandCursor
            }

            CustomText {
                text: header.getMonth(weekDayHeader.currentDate.getMonth())
                color: Themes.lavender

                anchors {
                    top: parent.top
                    topMargin: Themes.m_2
                    horizontalCenter: parent.horizontalCenter
                }

                font {
                    pointSize: Themes.text_sm
                    bold: true
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: Themes.w_6 + Themes.w_1
                    height: Themes.h_6 + Themes.h_1
                    color: Qt.rgba(Themes.lavender.r, Themes.lavender.g, Themes.lavender.b, 0.3)
                    radius: Themes.rounded_full
                }

            }

            CustomText {
                text: "GMT-04"

                anchors {
                    bottom: parent.bottom
                    horizontalCenter: parent.horizontalCenter
                }

                font {
                    pointSize: Themes.text_xs
                }

            }

        }

        Row {
            id: weekDayHeader

            property var currentDate: new Date()
            property var weekDayNumbers: getWeekDayNumbers(currentDate)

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

            Layout.fillWidth: true

            Repeater {
                model: 7

                Item {
                    width: parent.width / 7
                    height: day.implicitHeight + Themes.h_2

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
                            color: weekDayHeader.currentDate.getDate() === weekDayHeader.weekDayNumbers[index] ? Themes.lavender : Themes.subtext0

                            font {
                                pointSize: Themes.text_sm
                            }

                        }

                        CustomText {
                            width: parent.width
                            text: weekDayHeader.weekDayNumbers[index] === 1 ? header.getMonth(weekDayHeader.currentDate.getMonth() === 0 ? weekDayHeader.currentDate.getMonth() : weekDayHeader.currentDate.getMonth() + 1) + " " + weekDayHeader.weekDayNumbers[index] : weekDayHeader.weekDayNumbers[index]
                            horizontalAlignment: Text.AlignHCenter
                            color: weekDayHeader.currentDate.getDate() === weekDayHeader.weekDayNumbers[index] ? Themes.lavender : Themes.subtext0

                            font {
                                bold: true
                            }

                            Rectangle {
                                anchors.centerIn: parent
                                width: Themes.w_6 + Themes.w_1
                                height: Themes.h_6 + Themes.h_1
                                color: weekDayHeader.currentDate.getDate() === weekDayHeader.weekDayNumbers[index] ? Qt.rgba(Themes.lavender.r, Themes.lavender.g, Themes.lavender.b, 0.3) : "transparent"
                                radius: Themes.rounded_full
                            }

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

        Flickable {
            id: flickable

            property bool collectingMore: false
            property var activeTaskDialog: null
            property var dayColumns: new Array(7)
            property string pendingTitle: ""

            signal taskDeleteGroupRequested(string groupId)

            function collectGroup(groupId) {
                var ranges = [];
                var titleGuess = "";
                for (var i = 0; i < dayColumns.length; i++) {
                    var col = dayColumns[i];
                    if (!col || !col.events)
                        continue;

                    for (var j = 0; j < col.events.length; j++) {
                        var ev = col.events[j];
                        if (ev.groupId === groupId) {
                            ranges.push({
                                "dayIndex": i,
                                "startHour": ev.startTime,
                                "endHour": ev.endTime
                            });
                            if (!titleGuess && ev.title)
                                titleGuess = ev.title;

                        }
                    }
                }
                return {
                    "ranges": ranges,
                    "title": titleGuess
                };
            }

            function clearAllPending() {
                for (var i = 0; i < dayColumns.length; i++) {
                    var d = dayColumns[i];
                    if (d && d.pendingEvents !== undefined)
                        d.pendingEvents = [];

                }
            }

            function applyPending(rangesModel) {
                clearAllPending();
                for (var i = 0; i < rangesModel.count; i++) {
                    var r = rangesModel.get(i);
                    var tgt = dayColumns[r.dayIndex];
                    if (tgt) {
                        var arr = tgt.pendingEvents.slice(0);
                        arr.push({
                            "startTime": r.sHour,
                            "endTime": r.eHour,
                            "title": pendingTitle
                        });
                        tgt.pendingEvents = arr;
                    }
                }
            }

            function removeGroup(groupId) {
                if (!groupId)
                    return ;

                for (var i = 0; i < dayColumns.length; i++) {
                    var col = dayColumns[i];
                    if (!col || !col.events)
                        continue;

                    var remaining = [];
                    for (var j = 0; j < col.events.length; j++) {
                        var ev = col.events[j];
                        if (ev.groupId !== groupId)
                            remaining.push(ev);

                    }
                    if (remaining.length !== col.events.length) {
                        col.events = remaining;
                        col.eventsChanged();
                    }
                }
                flickable.taskDeleteGroupRequested(groupId);
            }

            contentHeight: Math.max(Themes.h_12 * 24, scrollView.height / 24)
            contentWidth: parent.width
            boundsBehavior: Flickable.StopAtBounds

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
                    Layout.fillHeight: true
                    Layout.fillWidth: true

                    Repeater {
                        model: 7

                        MouseArea {
                            id: dayColumn

                            property int dayIndex: index
                            property var events: []
                            property var pendingEvents: []
                            property int selectedEventIndex: -1
                            property var selectedEventData: null
                            property var pendingSelection: ({
                                "dayIndex": -1,
                                "startHour": 0,
                                "endHour": 0
                            })

                            signal taskDeleteRequested(int dayIndex, real startHour, real endHour, string title)
                            signal taskCreateRequested(int dayIndex, real startHour, real endHour, string title, string notes)
                            signal taskCreateRequestedMulti(int dayIndex, var ranges, string title, string notes)

                            function removeEventAt(i) {
                                if (i >= 0 && i < events.length) {
                                    var ev = events[i];
                                    var newArr = events.slice(0, i).concat(events.slice(i + 1));
                                    events = newArr;
                                    eventsChanged();
                                    taskDeleteRequested(dayIndex, ev.startTime, ev.endTime, ev.title);
                                }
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

                            function formatRange(startHour, endHour) {
                                return formatTime12Hour(startHour) + " – " + formatTime12Hour(endHour);
                            }

                            Component.onCompleted: {
                                flickable.dayColumns[dayIndex] = dayColumn;
                            }
                            Component.onDestruction: {
                                if (flickable.dayColumns[dayIndex] === dayColumn)
                                    flickable.dayColumns[dayIndex] = null;

                            }
                            width: parent.width / 7
                            height: parent.height
                            hoverEnabled: true
                            preventStealing: true
                            onPressed: function(mouse) {
                                flickable.interactive = false;
                                var clampedY = Math.max(0, Math.min(mouse.y, height));
                                eventCreator.startY = clampedY;
                                eventCreator.y = clampedY;
                                eventCreator.width = width - 12;
                                eventCreator.height = 0;
                                eventCreator.startTime = (clampedY / height) * 24;
                                eventCreator.endTime = eventCreator.startTime;
                                eventCreator.visible = true;
                            }
                            onPositionChanged: function(mouse) {
                                if (pressed) {
                                    var clampedY = Math.max(0, Math.min(mouse.y, height));
                                    var minY = Math.min(eventCreator.startY, clampedY);
                                    var maxY = Math.max(eventCreator.startY, clampedY);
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
                            }
                            onReleased: function(mouse) {
                                flickable.interactive = true;
                                if (eventCreator.height > 0) {
                                    var startTime = Math.max(0, Math.min(eventCreator.startTime, 24));
                                    var endTime = Math.max(0, Math.min(eventCreator.endTime, 24));
                                    if (flickable.collectingMore && flickable.activeTaskDialog) {
                                        flickable.activeTaskDialog.rangesModelRef.append({
                                            "dayIndex": dayIndex,
                                            "sHour": startTime,
                                            "eHour": endTime
                                        });
                                        flickable.collectingMore = false;
                                        flickable.applyPending(flickable.activeTaskDialog.rangesModelRef);
                                        Qt.callLater(function() {
                                            flickable.activeTaskDialog.open();
                                        });
                                    } else {
                                        pendingSelection = ({
                                            "dayIndex": dayIndex,
                                            "startHour": startTime,
                                            "endHour": endTime
                                        });
                                        // position popover anchor at cursor (in week coords)
                                        var pos = dayColumn.mapToItem(week, mouse.x, mouse.y);
                                        createAnchor.x = pos.x;
                                        createAnchor.y = pos.y;
                                        createPopover.parent = createAnchor;
                                        createPopover.direction = "right";
                                        createPopover.open();
                                    }
                                }
                                eventCreator.visible = false;
                            }

                            // Anchors for popover positioning
                            Item {
                                id: createAnchor

                                width: 1
                                height: 1
                            }

                            Item {
                                id: eventAnchor

                                width: 1
                                height: 1
                            }

                            // ---------- CREATE POPOVER (Add task…) ----------
                            Popover {
                                id: createPopover

                                width: 220
                                height: implicitHeight
                                modal: true
                                focus: true
                                direction: "right"

                                contentItem: Column {
                                    spacing: 4
                                    padding: 6

                                    // Use your dropdown item as a row inside the popover
                                    DropDownItem {
                                        buttonText: "Add task…"
                                        onMenuItemClicked: {
                                            createPopover.close();
                                            taskDialog.openWith(pendingSelection);
                                        }
                                    }

                                    DropDownItem {
                                        buttonText: "Cancel"
                                        onMenuItemClicked: createPopover.close()
                                    }

                                }

                            }

                            // ---------- EVENT CONTEXT POPOVER (Edit/Delete) ----------
                            Popover {
                                id: eventPopover

                                property int targetIndex: -1
                                property var targetData: null

                                width: 220
                                height: implicitHeight
                                modal: true
                                focus: true
                                direction: "right"

                                contentItem: Column {
                                    spacing: 4
                                    padding: 6

                                    DropDownItem {
                                        buttonText: "Edit task(s)…"
                                        onMenuItemClicked: {
                                            eventPopover.close();
                                            taskDialog.openForEditFromEvent(eventPopover.targetData, dayIndex, eventPopover.targetIndex);
                                        }
                                    }

                                    DropDownItem {
                                        buttonText: "Delete task(s)"
                                        onMenuItemClicked: {
                                            eventPopover.close();
                                            if (eventPopover.targetData && eventPopover.targetData.groupId)
                                                flickable.removeGroup(eventPopover.targetData.groupId);
                                            else
                                                dayColumn.removeEventAt(eventPopover.targetIndex);
                                        }
                                    }

                                }

                            }

                            Dialog {
                                id: taskDialog

                                property int dIndex: 0
                                property real sHour: 0
                                property real eHour: 0
                                property bool editingMode: false
                                property string editingGroupId: ""
                                property bool editingSingle: false
                                property var editingSingleRef: ({
                                    "dayIndex": -1,
                                    "index": -1
                                })
                                property alias rangesModelRef: rangesModel

                                function openWith(sel) {
                                    editingMode = false;
                                    editingGroupId = "";
                                    editingSingle = false;
                                    editingSingleRef = ({
                                        "dayIndex": -1,
                                        "index": -1
                                    });
                                    dIndex = sel.dayIndex;
                                    sHour = sel.startHour;
                                    eHour = sel.endHour;
                                    rangesModel.clear();
                                    rangesModel.append({
                                        "dayIndex": dIndex,
                                        "sHour": sHour,
                                        "eHour": eHour
                                    });
                                    if (!titleField.text)
                                        titleField.text = "";

                                    notesField.text = "";
                                    flickable.activeTaskDialog = taskDialog;
                                    flickable.pendingTitle = titleField.text;
                                    open();
                                    flickable.applyPending(rangesModel);
                                }

                                function openForEditFromEvent(ev, dayIdx, evIndex) {
                                    editingMode = true;
                                    editingGroupId = ev.groupId || "";
                                    editingSingle = !ev.groupId;
                                    editingSingleRef = ({
                                        "dayIndex": dayIdx,
                                        "index": evIndex
                                    });
                                    rangesModel.clear();
                                    if (ev.groupId) {
                                        var pack = flickable.collectGroup(ev.groupId);
                                        for (var i = 0; i < pack.ranges.length; i++) {
                                            var r = pack.ranges[i];
                                            rangesModel.append({
                                                "dayIndex": r.dayIndex,
                                                "sHour": r.startHour,
                                                "eHour": r.endHour
                                            });
                                        }
                                        titleField.text = pack.title || ev.title || "";
                                    } else {
                                        rangesModel.append({
                                            "dayIndex": dayIdx,
                                            "sHour": ev.startTime,
                                            "eHour": ev.endTime
                                        });
                                        titleField.text = ev.title || "";
                                    }
                                    notesField.text = "";
                                    flickable.activeTaskDialog = taskDialog;
                                    flickable.pendingTitle = titleField.text;
                                    open();
                                    flickable.applyPending(rangesModel);
                                }

                                modal: true
                                title: taskDialog.editingMode ? "Edit Task" : "Add Task"
                                standardButtons: Dialog.Ok | Dialog.Cancel
                                onRejected: {
                                    flickable.collectingMore = false;
                                    flickable.activeTaskDialog = null;
                                    flickable.clearAllPending();
                                    flickable.pendingTitle = "";
                                }
                                onAccepted: {
                                    var ranges = [];
                                    for (var i = 0; i < rangesModel.count; i++) {
                                        var r = rangesModel.get(i);
                                        ranges.push({
                                            "dayIndex": r.dayIndex,
                                            "startHour": r.sHour,
                                            "endHour": r.eHour
                                        });
                                    }
                                    var taskName = (titleField.text && titleField.text.trim().length) ? titleField.text.trim() : "Untitled task";
                                    var groupId;
                                    if (editingMode && editingGroupId) {
                                        groupId = editingGroupId;
                                        flickable.removeGroup(editingGroupId);
                                    } else if (editingMode && editingSingle) {
                                        var ref = editingSingleRef;
                                        if (ref.dayIndex >= 0 && ref.index >= 0 && flickable.dayColumns[ref.dayIndex])
                                            flickable.dayColumns[ref.dayIndex].removeEventAt(ref.index);

                                        groupId = "gid-" + Date.now() + "-" + Math.floor(Math.random() * 1e+06);
                                    } else {
                                        groupId = "gid-" + Date.now() + "-" + Math.floor(Math.random() * 1e+06);
                                    }
                                    for (var j = 0; j < ranges.length; j++) {
                                        var rr = ranges[j];
                                        var target = flickable.dayColumns[rr.dayIndex];
                                        if (target) {
                                            var ev = {
                                                "title": taskName,
                                                "startTime": rr.startHour,
                                                "endTime": rr.endHour,
                                                "groupId": groupId
                                            };
                                            target.events = target.events.concat([ev]);
                                            target.taskCreateRequested(rr.dayIndex, rr.startHour, rr.endHour, ev.title, notesField.text);
                                        }
                                    }
                                    if (ranges.length === 1) {
                                        var rs = ranges[0];
                                        dayColumn.taskCreateRequested(rs.dayIndex, rs.startHour, rs.endHour, taskName, notesField.text);
                                    }
                                    dayColumn.taskCreateRequestedMulti(dIndex, ranges, taskName, notesField.text);
                                    editingMode = false;
                                    editingGroupId = "";
                                    editingSingle = false;
                                    editingSingleRef = ({
                                        "dayIndex": -1,
                                        "index": -1
                                    });
                                    flickable.collectingMore = false;
                                    flickable.activeTaskDialog = null;
                                    flickable.clearAllPending();
                                    flickable.pendingTitle = "";
                                }

                                ListModel {
                                    id: rangesModel
                                }

                                contentItem: Column {
                                    spacing: 8
                                    padding: 12

                                    Column {
                                        spacing: 6

                                        Repeater {
                                            model: rangesModel

                                            Row {
                                                spacing: 8

                                                Label {
                                                    function fmt(h) {
                                                        var hh = Math.floor(h), mm = Math.round((h - hh) * 60);
                                                        var ap = (hh >= 12) ? "PM" : "AM";
                                                        var hh12 = ((hh % 12) === 0) ? 12 : (hh % 12);
                                                        var mm2 = (mm < 10 ? "0" : "") + mm;
                                                        return hh12 + ":" + mm2 + " " + ap;
                                                    }

                                                    text: {
                                                        var wd = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"][model.dayIndex];
                                                        wd + "  " + fmt(model.sHour) + " → " + fmt(model.eHour);
                                                    }
                                                }

                                                Button {
                                                    text: "Remove"
                                                    visible: rangesModel.count > 1
                                                    onClicked: {
                                                        rangesModel.remove(index);
                                                        flickable.applyPending(rangesModel);
                                                    }
                                                }

                                            }

                                        }

                                        Button {
                                            id: addTimeBtn

                                            text: taskDialog.editingMode ? "Add another time (edit)" : "Add another time"
                                            flat: true
                                            visible: true
                                            enabled: true
                                            padding: 8
                                            onClicked: {
                                                flickable.collectingMore = true;
                                                taskDialog.close();
                                            }
                                            implicitWidth: Math.max(160, contentItem.implicitWidth + 16)
                                            implicitHeight: Math.max(32, contentItem.implicitHeight + 8)
                                            Accessible.name: text

                                            contentItem: Label {
                                                text: addTimeBtn.text
                                                color: (Themes && Themes.text) ? Themes.text : (Qt.styleHints && Qt.styleHints.colorScheme === Qt.Dark ? "#FFFFFF" : "#000000")
                                                horizontalAlignment: Text.AlignHCenter
                                                verticalAlignment: Text.AlignVCenter
                                                elide: Text.ElideRight
                                                font.pointSize: Themes.text_sm
                                                anchors.fill: parent
                                                padding: 0
                                            }

                                            background: Rectangle {
                                                radius: Themes.rounded_sm
                                                color: "transparent"
                                                border.color: Themes.surface0
                                                border.width: 1
                                            }

                                        }

                                    }

                                    TextField {
                                        id: titleField

                                        placeholderText: "Task name"
                                        onTextChanged: {
                                            flickable.pendingTitle = text;
                                            flickable.applyPending(rangesModel);
                                        }
                                    }

                                    TextArea {
                                        id: notesField

                                        placeholderText: "Notes (optional)"
                                        wrapMode: Text.Wrap
                                        implicitHeight: 80
                                    }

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

                            Item {
                                anchors.fill: parent

                                Repeater {
                                    model: dayColumn.pendingEvents

                                    Rectangle {
                                        y: modelData.startTime * (dayColumn.height / 24)
                                        width: dayColumn.width - 12
                                        height: (modelData.endTime - modelData.startTime) * (dayColumn.height / 24)
                                        color: "#9aa0a6"
                                        opacity: 0.25
                                        radius: Themes.rounded_sm
                                        border.color: "#9aa0a6"
                                        border.width: 1
                                        z: 1

                                        Text {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            anchors.top: parent.top
                                            anchors.topMargin: 2
                                            text: (modelData.title && modelData.title.length) ? modelData.title : ""
                                            font.pointSize: Themes.text_xs
                                            color: Themes.text
                                            elide: Text.ElideRight
                                            width: parent.width - 8
                                            horizontalAlignment: Text.AlignHCenter
                                        }

                                    }

                                }

                            }

                            Item {
                                anchors.fill: parent

                                Repeater {
                                    model: dayColumn.events

                                    Rectangle {
                                        y: modelData.startTime * (dayColumn.height / 24)
                                        width: dayColumn.width - 12
                                        height: (modelData.endTime - modelData.startTime) * (dayColumn.height / 24)
                                        color: Themes.lavender
                                        radius: Themes.rounded_sm
                                        z: 2

                                        Column {
                                            anchors.fill: parent
                                            anchors.margins: 4
                                            spacing: 2

                                            Text {
                                                text: modelData.title
                                                font.bold: true
                                                font.pointSize: Themes.text_xs
                                                horizontalAlignment: Text.AlignHCenter
                                                elide: Text.ElideRight
                                                width: parent.width
                                            }

                                            Text {
                                                text: dayColumn.formatRange(modelData.startTime, modelData.endTime)
                                                font.pointSize: Themes.text_xs
                                                horizontalAlignment: Text.AlignHCenter
                                                color: Themes.subtext0
                                                width: parent.width
                                                elide: Text.ElideRight
                                            }

                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                if (mouse.button === Qt.RightButton) {
                                                    dayColumn.selectedEventIndex = index;
                                                    dayColumn.selectedEventData = modelData;
                                                    var g = dayColumn.mapToItem(week, mouse.x, mouse.y);
                                                    eventAnchor.x = g.x;
                                                    eventAnchor.y = g.y;
                                                    eventPopover.parent = eventAnchor;
                                                    eventPopover.targetIndex = index;
                                                    eventPopover.targetData = modelData;
                                                    eventPopover.direction = "right";
                                                    eventPopover.open();
                                                } else {
                                                    console.log("Event clicked:", modelData.title);
                                                }
                                            }
                                            onPressAndHold: function(mouse) {
                                                dayColumn.selectedEventIndex = index;
                                                dayColumn.selectedEventData = modelData;
                                                var g = dayColumn.mapToItem(week, mouse.x, mouse.y);
                                                eventAnchor.x = g.x;
                                                eventAnchor.y = g.y;
                                                eventPopover.parent = eventAnchor;
                                                eventPopover.targetIndex = index;
                                                eventPopover.targetData = modelData;
                                                eventPopover.direction = "right";
                                                eventPopover.open();
                                            }
                                        }

                                    }

                                }

                            }

                            Rectangle {
                                id: eventCreator

                                property real startY: 0
                                property real startTime: 0
                                property real endTime: 0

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

                                Behavior on height {
                                    NumberAnimation {
                                        duration: Themes.duration_75
                                        easing.type: Easing.OutQuad
                                    }

                                }

                            }

                            // time arm
                            Rectangle {
                                property date currentTime: new Date()
                                property real hourHeight: Math.max(Themes.h_12, scrollView.height / 24)

                                visible: weekDayHeader.currentDate.getDate() === weekDayHeader.weekDayNumbers[index]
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
