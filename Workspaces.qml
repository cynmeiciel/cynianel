import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// Hyprland workspace indicators. Click to switch, scroll to cycle.
// Focused = wide pink pill with number; others = cyan dots.
Pill {
    id: root
    spacing: 20

    // Name of the special workspace (without the "special:" prefix) last seen open/closed.
    property string scratchpadName: ""
    property bool scratchpadOpen: false

    function isFocused(ws) {
        return Hyprland.focusedWorkspace && ws.id === Hyprland.focusedWorkspace.id;
    }

    // Hyprland.workspaces only tells us a special workspace exists, not whether it's
    // currently toggled open, so seed initial state from hyprctl and track changes via rawEvent.
    Process {
        id: scratchpadProbe
        command: ["hyprctl", "-j", "monitors"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const special = JSON.parse(text).find(m => m.specialWorkspace?.id);
                root.scratchpadOpen = !!special;
                if (special) root.scratchpadName = special.specialWorkspace.name.replace("special:", "");
            }
        }
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name !== "activespecialv2") return;
            const [id, name] = event.data.split(",");
            root.scratchpadOpen = id !== "";
            if (name) root.scratchpadName = name.replace("special:", "");
        }
    }

    WheelHandler {
        onWheel: (e) => {
            if (e.angleDelta.y < 0) Hyprland.dispatch("workspace e+1");
            else Hyprland.dispatch("workspace e-1");
        }
    }

    // While the scratchpad is open, the workspace dots shrink away and merge
    // into this single long pill instead of sharing the bar with it.
    Rectangle {
        id: scratchpadBar
        Layout.alignment: Qt.AlignVCenter
        implicitWidth: 90
        implicitHeight: root.scratchpadOpen ? 18 : 0
        radius: 9
        color: sh.hovered ? Theme.pink : Theme.blue
        opacity: root.scratchpadOpen ? 1 : 0
        visible: opacity > 0

        Behavior on implicitHeight { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 300 } }
        Behavior on color { ColorAnimation { duration: 300 } }

        Icon {
            anchors.centerIn: parent
            text: "inventory_2"
            color: Theme.base
            font.pixelSize: 12
        }

        HoverHandler { id: sh }
        TapHandler {
            onTapped: Hyprland.dispatch("togglespecialworkspace " + root.scratchpadName)
        }
    }

    Repeater {
        model: Hyprland.workspaces

        Rectangle {
            id: dot
            required property var modelData
            readonly property bool focused: root.isFocused(modelData)

            visible: modelData.id > 0 && opacity > 0
            Layout.alignment: Qt.AlignVCenter
            implicitWidth: focused ? 18 : 14
            implicitHeight: root.scratchpadOpen ? 0 : (focused ? 18 : 14)
            radius: focused ? 18 : 14
            opacity: root.scratchpadOpen ? 0 : 1
            color: focused ? Theme.pink
                 : hh.hovered ? Theme.pink
                 : Theme.cyan
            Behavior on implicitWidth { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
            Behavior on implicitHeight { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
            Behavior on opacity { NumberAnimation { duration: 300 } }
            Behavior on color { ColorAnimation { duration: 300 } }

            Text {
                anchors.centerIn: parent
                visible: dot.focused
                text: dot.modelData.id
                color: Theme.blue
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
