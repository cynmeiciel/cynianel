import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications

// New notifications, stacked in the top right corner of the focused monitor.
PanelWindow {
    id: root
    visible: Notifs.popups.length > 0
    anchors { top: true; right: true }
    margins { top: Theme.gap; right: Theme.gap }
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    implicitWidth: 360
    implicitHeight: Math.max(1, column.implicitHeight)
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay

    Column {
        id: column
        width: parent.width
        spacing: 8

        Repeater {
            // ScriptModel keeps the existing cards (and their timers) when the list changes.
            model: ScriptModel { values: Notifs.popups.slice(0, 5) }

            Rectangle {
                id: frame
                required property var modelData
                width: column.width
                height: card.implicitHeight
                radius: Theme.radius
                color: Theme.overlay

                NotifCard { id: card; anchors.fill: parent; notif: frame.modelData }

                // Pink outline, unless the card already has the red one.
                Rectangle {
                    anchors.fill: parent
                    visible: !card.critical
                    radius: Theme.radius
                    color: "transparent"
                    border.width: 1
                    border.color: Qt.rgba(Theme.pink.r, Theme.pink.g, Theme.pink.b, 0.4)
                }

                // Critical ones stay until clicked. Hovering pauses the countdown.
                Timer {
                    interval: frame.modelData?.expireTimeout > 0 ? frame.modelData.expireTimeout : 6000
                    running: !card.critical && !card.hovered
                    onTriggered: Notifs.hidePopup(frame.modelData)
                }

                NumberAnimation on opacity { from: 0; to: 1; duration: 200 }
            }
        }
    }
}
