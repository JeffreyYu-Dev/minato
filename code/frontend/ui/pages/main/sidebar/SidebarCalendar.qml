import Minato 1.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

Column {
    property string name
    property string calendarId
    property var calendarData
    property color calendarColour: calendarData && calendarData.colour ? calendarData.colour : Themes.lavender

    function colorToHex(color) {
        var red = Math.round(color.r * 255).toString(16).padStart(2, '0');
        var green = Math.round(color.g * 255).toString(16).padStart(2, '0');
        var blue = Math.round(color.b * 255).toString(16).padStart(2, '0');
        return "#" + red + green + blue;
    }

    function categoryIdentifier(category) {
        if (!category)
            return "";

        return category.id !== undefined && category.id !== null && category.id !== "" ? category.id : category.title;
    }

    function calendarIdentifier(calendar) {
        if (!calendar)
            return "";

        return calendar.id !== undefined && calendar.id !== null && calendar.id !== "" ? calendar.id : calendar.title;
    }

    function updateCalendarCategoryToggle(targetCalendarId, targetCategoryId, enabled) {
        var calendars = AppState.sidebarCalendars || [];
        var updatedCalendars = [];
        for (var i = 0; i < calendars.length; i++) {
            var calendar = calendars[i];
            var currentCalendarId = calendarIdentifier(calendar);
            if (currentCalendarId === targetCalendarId) {
                var calendarCopy = Object.assign({
                }, calendar);
                var categories = calendar.categories ? calendar.categories.slice() : [];
                for (var j = 0; j < categories.length; j++) {
                    var category = categories[j];
                    if (categoryIdentifier(category) === targetCategoryId) {
                        var categoryCopy = Object.assign({
                        }, category);
                        categoryCopy.enabled = enabled;
                        categories.splice(j, 1, categoryCopy);
                        break;
                    }
                }
                calendarCopy.categories = categories;
                updatedCalendars.push(calendarCopy);
            } else {
                updatedCalendars.push(calendar);
            }
        }
        AppState.sidebarCalendars = updatedCalendars;
    }

    width: parent.width
    spacing: 0

    CalendarController {
        id: calendarController

        onCreateCategorySuccess: (success) => {
            console.log(success);
            if (success) {
                calendarController.refreshCalendars();
                createCategoryPopup.close();
            }
        }
        onUpdateCalendarColourSuccess: (success) => {
            if (success)
                changeCalendarColourPopup.close();

        }
    }

    Modal {
        id: renameCalendarPopup

        property string newName: name

        width: Math.min(parent.width * 0.4, 600)

        Column {
            width: parent.width
            spacing: Themes.m_2

            Label {
                width: parent.width
                text: qsTr("Rename")
                font.family: Themes.defaultFont
                font.pointSize: Themes.text_base
                color: Themes.text
                font.weight: Themes.font_bold
            }

            TextField {
                width: parent.width
                text: name
                placeholderText: qsTr("rename")
                font.family: Themes.defaultFont
                font.pointSize: Themes.text_base
                color: Themes.text
                padding: Themes.p_2
                placeholderTextColor: Themes.subtext0
                onTextEdited: () => {
                    renameCalendarPopup.newName = this.text;
                }

                background: Rectangle {
                    radius: Themes.rounded_sm
                    border.color: Themes.surface0
                    color: "transparent"
                }

            }

            CustomButton {
                text: "Confirm"
                enabled: renameCalendarPopup.newName != name
                onClicked: {
                    console.log(renameCalendarPopup.newName);
                }
            }

        }

    }

    Modal {
        id: createCategoryPopup

        property string categoryName: ""
        property color selectedColour: Themes.getColourPalette()[0]

        onAboutToShow: {
            categoryNameInput.forceActiveFocus();
        }
        onClosed: {
            categoryNameInput.text = "";
            selectedColour = Themes.getColourPalette()[0];
        }
        width: Math.min(parent.width * 0.4, 600)

        ColumnLayout {
            width: parent.width
            spacing: Themes.m_4

            Column {
                Layout.fillWidth: true
                spacing: Themes.m_2

                Label {
                    width: parent.width
                    text: qsTr("Category Name")
                    font.family: Themes.defaultFont
                    font.pointSize: Themes.text_base
                    color: Themes.text
                    font.weight: Themes.font_bold
                }

                TextField {
                    id: categoryNameInput

                    width: parent.width
                    placeholderText: qsTr("classes")
                    font.family: Themes.defaultFont
                    font.pointSize: Themes.text_base
                    color: Themes.lavender
                    padding: Themes.p_2
                    placeholderTextColor: Themes.subtext0
                    onTextEdited: (text) => {
                        createCategoryPopup.categoryName = this.text;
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
                    text: qsTr("Colour")
                    font.family: Themes.defaultFont
                    font.pointSize: Themes.text_base
                    color: Themes.text
                    font.weight: Themes.font_bold
                }

                Row {
                    spacing: Themes.m_2

                    Repeater {
                        model: Themes.getColourPalette()

                        Rectangle {
                            width: Themes.w_4
                            height: Themes.h_4
                            radius: Themes.rounded_full
                            color: createCategoryPopup.selectedColour === modelData ? modelData : Qt.rgba(modelData.r, modelData.g, modelData.b, 0.2)

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    createCategoryPopup.selectedColour = modelData;
                                }
                            }

                        }

                    }

                }

            }

            RowLayout {
                spacing: Themes.m_2

                CustomButton {
                    text: "Create!"
                    enabled: createCategoryPopup.categoryName && createCategoryPopup.selectedColour
                    onClicked: {
                        calendarController.createCategory(calendarId, createCategoryPopup.categoryName, createCategoryPopup.selectedColour);
                    }
                }

                CustomButton {
                    text: "Cancel"
                    onClicked: {
                        createCategoryPopup.close();
                    }
                }

            }

        }

    }

    Modal {
        id: changeCalendarColourPopup

        property color selectedColour: calendarColour

        width: Math.min(parent.width * 0.4, 600)
        onAboutToShow: {
            selectedColour = calendarColour;
        }
        onClosed: {
            selectedColour = calendarColour;
        }

        ColumnLayout {
            width: parent.width
            spacing: Themes.m_4

            Column {
                Layout.fillWidth: true
                spacing: Themes.m_2

                Label {
                    text: qsTr("Change Calendar Colour")
                    font.family: Themes.defaultFont
                    font.pointSize: Themes.text_base
                    color: Themes.text
                    font.weight: Themes.font_bold
                }

                Row {
                    spacing: Themes.m_2

                    Repeater {
                        model: Themes.getColourPalette()

                        Rectangle {
                            width: Themes.w_4
                            height: Themes.h_4
                            radius: Themes.rounded_full
                            color: changeCalendarColourPopup.selectedColour === modelData ? modelData : Qt.rgba(modelData.r, modelData.g, modelData.b, 0.2)

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    changeCalendarColourPopup.selectedColour = modelData;
                                }
                            }

                        }

                    }

                }

            }

            RowLayout {
                spacing: Themes.m_2

                CustomButton {
                    text: "Change"
                    enabled: {
                        return changeCalendarColourPopup.selectedColour.toString() !== calendarColour.toString();
                    }
                    onClicked: {
                        var colorHex = colorToHex(changeCalendarColourPopup.selectedColour);
                        calendarController.updateCalendarColour(calendarId, colorHex);
                    }
                }

                CustomButton {
                    text: "Cancel"
                    onClicked: {
                        changeCalendarColourPopup.close();
                    }
                }

            }

        }

    }

    DropDown {
        id: calendarMenu

        offset: Themes.m_2

        Column {
            width: parent.width

            CustomText {
                text: name
                color: calendarColour
                padding: Themes.p_1
                leftPadding: Themes.p_2
                rightPadding: Themes.p_2

                font {
                    pointSize: Themes.base
                }

            }

            Rectangle {
                width: parent.width
                height: 1
                color: Themes.surface0
            }

        }

        DropDownItem {
            buttonText: "Create category"
            onMenuItemClicked: () => {
                createCategoryPopup.open();
            }
        }

        DropDownItem {
            buttonText: "Rename"
            onMenuItemClicked: () => {
                renameCalendarPopup.open();
            }
        }

        DropDownItem {
            buttonText: "Change colour"
            onMenuItemClicked: () => {
                changeCalendarColourPopup.open();
            }
        }

    }

    Rectangle {
        property bool isSelected: AppState.selectedCalendar === calendarId || AppState.selectedCalendar === calendarIdentifier(calendarData)

        width: parent.width
        height: calendar.height
        color: isSelected ? Qt.rgba(calendarColour.r, calendarColour.g, calendarColour.b, 0.5) : Qt.rgba(calendarColour.r, calendarColour.g, calendarColour.b, 0.3)
        radius: Themes.rounded_xs
        border.color: isSelected ? calendarColour : "transparent"
        border.width: isSelected ? 2 : 0

        CustomButton {
            id: calendar

            leftPadding: Themes.p_2
            rightPadding: Themes.p_2
            topPadding: Themes.p_1
            bottomPadding: Themes.p_1
            background: null
            text: name
            palette.buttonText: calendarColour
            font.pointSize: Themes.text_sm

            icon {
                color: calendarColour
                source: "qrc:assets/icons/calendar"
            }

        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onPressed: (mouse) => {
                if (mouse.button === Qt.RightButton) {
                    calendarMenu.open();
                } else if (mouse.button === Qt.LeftButton) {
                    // Select this calendar
                    var calId = calendarId || calendarIdentifier(calendarData);
                    AppState.setSelectedCalendar(calId);
                }
            }
        }

    }

    Row {
        width: parent.width - 1 - 1 - Themes.m_4
        spacing: Themes.m_1

        // THIS IS A SPACER
        Rectangle {
            height: 1
            width: 1
            color: 'transparent'
        }

        // VERTICAL LINE
        Rectangle {
            height: categories.implicitHeight
            width: 1
            color: Qt.rgba(calendarColour.r, calendarColour.g, calendarColour.b, 0.3)
        }

        Column {
            id: categories

            spacing: Themes.m_1 / 2
            width: parent.width
            topPadding: Themes.p_1 / 2

            Repeater {
                model: calendarData && calendarData.categories ? calendarData.categories : []

                CalendarCategory {
                    name: modelData.title
                    toggled: modelData.enabled
                    colour: modelData.colour
                    calendarId: calendarIdentifier(calendarData)
                    categoryId: categoryIdentifier(modelData)
                    onCategoryToggleRequested: function(calId, catId, isEnabled) {
                        updateCalendarCategoryToggle(calId, catId, isEnabled);
                    }
                }

            }

        }

    }

}
