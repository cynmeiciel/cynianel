import QtQuick
import QtQuick.Layouts

// Center clock. Click to toggle a calendar popup.
Pill {
    id: root
    property var bar
    spacing: 4
    hovered: hh.hovered || popupOpen
    property bool popupOpen: false

    property var now: new Date()
    Timer {
        interval: 1000; running: true; repeat: true
        onTriggered: root.now = new Date()
    }

    StatText {
        Layout.topMargin: Theme.textNudge
        samples: ["00:00"]
        font.bold: true
        text: Qt.formatDateTime(root.now, "HH:mm")
    }

    Rectangle {  // separator
        Layout.alignment: Qt.AlignVCenter
        implicitWidth: 1; implicitHeight: 14
        color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.2)
    }

    StatText {
        Layout.topMargin: Theme.textNudge
        samples: ["Wednesday, 30 September 2026", "Wednesday, 28 September 2028"]
        horizontalAlignment: Text.AlignHCenter
        text: Qt.formatDateTime(root.now, "dddd, dd MMMM yyyy")
        color: Theme.cyan
    }

    HoverHandler { id: hh }
    TapHandler { onTapped: root.popupOpen = !root.popupOpen }

    Calendar {
        anchorItem: root
        bar: root.bar
        now: root.now
        isOpen: root.popupOpen
        onClosed: root.popupOpen = false
    }
}
