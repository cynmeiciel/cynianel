import QtQuick
import QtQuick.Layouts
import Quickshell

// Bell button: toggles the swaync notification panel. Right-click toggles DnD.
Pill {
    id: root
    hovered: hh.hovered

    Icon {
        Layout.alignment: Qt.AlignVCenter
        text: "notifications"
        color: root.hovered ? Theme.pinkHot : Theme.pink
    }

    HoverHandler { id: hh; cursorShape: Qt.PointingHandCursor }
    TapHandler {
        acceptedButtons: Qt.LeftButton
        onTapped: Quickshell.execDetached(["swaync-client", "-t", "-sw"])
    }
    TapHandler {
        acceptedButtons: Qt.RightButton
        onTapped: Quickshell.execDetached(["swaync-client", "-d", "-sw"])
    }
}
