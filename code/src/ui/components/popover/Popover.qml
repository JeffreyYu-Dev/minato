import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import components 1.0
import themes 1.0

Popup {
    id: root

    property int offset: 10
    property string direction: "right" // desired default: "right", "left", "top", "bottom"

    // Utility to clamp a value
    function clamp(value, minValue, maxValue) {
        return Math.min(Math.max(value, minValue), maxValue);
    }

    width: 200
    height: 100
    modal: true
    focus: true
    // Compute x based on direction and available space
    x: {
        var targetX = 0;
        var availableRight = app.width - (parent ? parent.x + parent.width : 0);
        var availableLeft = parent ? parent.x : 0;
        if (direction === "right") {
            if (availableRight >= width + offset)
                targetX = parent.x + parent.width + offset;
            else if (availableLeft >= width + offset)
                targetX = parent.x - width - offset;
            else
                targetX = clamp(parent.x + parent.width + offset, 0, app.width - width);
        } else if (direction === "left") {
            if (availableLeft >= width + offset)
                targetX = parent.x - width - offset;
            else if (availableRight >= width + offset)
                targetX = parent.x + parent.width + offset;
            else
                targetX = clamp(parent.x - width - offset, 0, app.width - width);
        } else {
            // default center
            targetX = clamp(parent.x, 0, app.width - width);
        }
        return targetX;
    }
    // Compute y based on direction and available space
    y: {
        var targetY = 0;
        var availableTop = parent ? parent.y : 0;
        var availableBottom = app.height - (parent ? parent.y + parent.height : 0);
        if (direction === "bottom") {
            if (availableBottom >= height + offset)
                targetY = parent.y + parent.height + offset;
            else if (availableTop >= height + offset)
                targetY = parent.y - height - offset;
            else
                targetY = clamp(parent.y + parent.height + offset, 0, app.height - height);
        } else if (direction === "top") {
            if (availableTop >= height + offset)
                targetY = parent.y - height - offset;
            else if (availableBottom >= height + offset)
                targetY = parent.y + parent.height + offset;
            else
                targetY = clamp(parent.y - height - offset, 0, app.height - height);
        } else {
            // default center
            targetY = clamp(parent.y, 0, app.height - height);
        }
        return targetY;
    }

    Overlay.modal: Rectangle {
        color: "transparent"
    }

    background: Rectangle {
        color: Themes.base
        border.color: Themes.crust
        radius: Themes.rounded_lg
    }

}
