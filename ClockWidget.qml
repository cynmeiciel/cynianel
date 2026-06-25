import QtQuick
import QtQuick.Layouts

// Center clock. Click to toggle a calendar popup.
Pill {
    id: root
    property var bar
    spacing: 8
    hovered: hh.hovered || popupOpen
    property bool popupOpen: false

    property var now: new Date()
    Timer {
        interval: 1000; running: true; repeat: true
        onTriggered: root.now = new Date()
    }

    Text {
        Layout.alignment: Qt.AlignVCenter
        text: Qt.formatDateTime(root.now, "HH:mm")
        color: Theme.text
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
        font.bold: true
    }

    Rectangle {  // separator
        Layout.alignment: Qt.AlignVCenter
        implicitWidth: 1; implicitHeight: 14
        color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.2)
    }

    Text {
        Layout.alignment: Qt.AlignVCenter
        text: Qt.formatDateTime(root.now, "dddd, dd MMMM yyyy")
        color: Theme.cyan
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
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
