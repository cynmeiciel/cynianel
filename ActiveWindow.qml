import QtQuick
import QtQuick.Layouts
import Quickshell.Wayland

// Focused window title (compositor-agnostic via the Wayland toplevel manager).
Pill {
    id: root
    spacing: 7
    readonly property var win: ToplevelManager.activeToplevel
    visible: win !== null && title.text.length > 0

    Icon {
        Layout.alignment: Qt.AlignVCenter
        text: "desktop_windows"
        color: Theme.cyan
        font.pixelSize: 15
    }

    Text {
        id: title
        Layout.alignment: Qt.AlignVCenter
        Layout.maximumWidth: 360
        text: root.win ? (root.win.title || root.win.appId || "") : ""
        color: Theme.text
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
        elide: Text.ElideRight
    }
}
