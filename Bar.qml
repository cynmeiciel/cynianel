import QtQuick
import Quickshell

// Floating top panel: anchored to the top edge with margins, rounded, soft border.
PanelWindow {
    id: bar
    required property var modelData   // injected by Variants in shell.qml
    screen: modelData

    anchors { top: true; left: true; right: true }
    margins {
        top: Theme.barMargin
        left: Theme.barMargin
        right: Theme.barMargin
    }
    implicitHeight: Theme.barHeight
    color: "transparent"

    // The bar surface (rounded floating "island").
    Rectangle {
        anchors.fill: parent
        radius: Theme.radius
        color: Theme.panel
        border.width: 3
        border.color: Theme.pink

        // ── Left: workspaces + focused window ──────────────────────
        Row {
            anchors.left: parent.left
            anchors.leftMargin: Theme.padding
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.gap

            Workspaces {}
            Tray {}
            ActiveWindow {}
        }

        // ── Center: clock ──────────────────────────────────────────
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            ClockWidget { bar: bar }
        }

        // ── Right: media, system status, clipboard, notepad, notifications ───
        Row {
            anchors.right: parent.right
            anchors.rightMargin: Theme.padding
            anchors.verticalCenter: parent.verticalCenter
            spacing: Theme.gap

            MediaPlayer { bar: bar }
            Pill {
                spacing: Theme.statGap
                Audio {}
                SysMon {} 
                Network {}
                Battery {}
            }
            Clipboard { bar: bar }
            Notepad { bar: bar }
            NotifToggle { bar: bar }
        }
    }
}
