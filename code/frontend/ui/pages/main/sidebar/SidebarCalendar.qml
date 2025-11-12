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
    property color calendarColour: calendarData.colour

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
                var calendarCopy = Object.assign({}, calendar);
                var categories = calendar.categories ? calendar.categories.slice() : [];
                for (var j = 0; j < categories.length; j++) {
                    var category = categories[j];
                    if (categoryIdentifier(category) === targetCategoryId) {
                        var categoryCopy = Object.assign({}, category);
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
        }
    }

    Rectangle {
        width: parent.width
        height: calendar.height
        color: calendarData.colour !== null ? Qt.rgba(calendarColour.r, calendarColour.g, calendarColour.b, 0.3) : Qt.rgba(Themes.lavender.r, Themes.lavender.g, Themes.lavender.b, 0.3)
        radius: Themes.rounded_xs

        CustomButton {
            id: calendar

            leftPadding: Themes.p_2
            rightPadding: Themes.p_2
            topPadding: Themes.p_1
            bottomPadding: Themes.p_1
            background: null
            text: name
            palette.buttonText: calendarData.colour !== null ? calendarColour : Themes.lavender
            font.pointSize: Themes.text_sm

            icon {
                color: calendarData.colour !== null ? calendarColour : Themes.lavender
                source: "qrc:assets/icons/calendar"
            }

        }

        Modal {
            id: renameCalendarPopup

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
                    // TODO: replace with actual calendar
                    placeholderText: qsTr("classes")
                    font.family: Themes.defaultFont
                    font.pointSize: Themes.text_base
                    color: Themes.lavender
                    padding: Themes.p_2
                    placeholderTextColor: Themes.subtext0
                    onTextEdited: () => {
                    }

                    background: Rectangle {
                        radius: Themes.rounded_sm
                        border.color: Themes.surface0
                        color: "transparent"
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

        DropDown {
            id: calendarMenu

            offset: Themes.m_2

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
            }

        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onPressed: (mouse) => {
                if (mouse.button === Qt.RightButton)
                    calendarMenu.open();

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
                model: calendarData.categories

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
