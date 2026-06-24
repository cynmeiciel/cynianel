import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland

// Hyprland workspace indicators. Click to switch, scroll to cycle.
// Focused = wide pink pill with number; others = cyan dots.
Pill {
    id: root
    spacing: 8

    function isFocused(ws) {
        return Hyprland.focusedWorkspace && ws.id === Hyprland.focusedWorkspace.id;
    }

    WheelHandler {
        onWheel: (e) => {
            if (e.angleDelta.y < 0) Hyprland.dispatch("workspace e+1");
            else Hyprland.dispatch("workspace e-1");
        }
    }

    Repeater {
        model: Hyprland.workspaces

        Rectangle {
            id: dot
            required property var modelData
            readonly property bool focused: root.isFocused(modelData)

            Layout.alignment: Qt.AlignVCenter
            implicitHeight: 10
            implicitWidth: focused ? 26 : 10
            radius: 5
            color: focused ? Theme.pink
                 : hh.hovered ? Theme.cyan
                 : Qt.rgba(Theme.cyan.r, Theme.cyan.g, Theme.cyan.b, 0.45)
            Behavior on implicitWidth { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: 160 } }

            Text {
                anchors.centerIn: parent
                visible: dot.focused
                text: dot.modelData.id
                color: Theme.base
                font.family: Theme.font
                font.pixelSize: 10
                font.bold: true
            }

            HoverHandler { id: hh }
            TapHandler {
                onTapped: Hyprland.dispatch("workspace " + dot.modelData.id)
            }
        }
    }
}
