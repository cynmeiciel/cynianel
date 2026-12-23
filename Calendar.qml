import QtQuick
import Quickshell

// Calendar popup anchored under the clock. Hand-rolled month grid (no extra modules).
PopupWindow {
    id: pop
    property Item anchorItem
    property var bar
    property var now: new Date()
    property bool isOpen: false
    signal closed()

    // The month currently shown (offset 0 = current month).
    property int monthOffset: 0
    property var view: {
        var d = new Date(now.getFullYear(), now.getMonth() + monthOffset, 1);
        return d;
    }

    visible: isOpen
    implicitWidth: 250
    implicitHeight: col.implicitHeight + 24
    color: "transparent"

    // Centered under the clock; resolved each time the popup opens.
    anchor {
        item: pop.anchorItem
        edges: Edges.Bottom
        gravity: Edges.Bottom
        margins.bottom: -(Theme.gap / 2 + 2)   // clear the bar's bottom edge
    }

    onIsOpenChanged: if (!isOpen) monthOffset = 0

    Rectangle {
        anchors.fill: parent
        radius: Theme.radius
        color: Theme.overlay
        border.width: 1
        border.color: Qt.rgba(Theme.pink.r, Theme.pink.g, Theme.pink.b, 0.25)

        Column {
            id: col
            anchors.fill: parent
            anchors.margins: 12
            spacing: 8

            // ── Header: month nav ──────────────────────────────────
            Item {
                width: parent.width
                height: 24
                Icon {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: "chevron_left"; color: Theme.cyan
                    MouseArea { anchors.fill: parent; anchors.margins: -6
                        cursorShape: Qt.PointingHandCursor; onClicked: pop.monthOffset-- }
                }
                Text {
                    anchors.centerIn: parent
                    text: Qt.formatDateTime(pop.view, "MMMM yyyy")
                    color: Theme.text; font.family: Theme.font
                    font.pixelSize: Theme.fontSize; font.bold: true
                }
                Icon {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: "chevron_right"; color: Theme.cyan
                    MouseArea { anchors.fill: parent; anchors.margins: -6
                        cursorShape: Qt.PointingHandCursor; onClicked: pop.monthOffset++ }
                }
            }

            // ── Weekday header ─────────────────────────────────────
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                Repeater {
                    model: ["Mo","Tu","We","Th","Fr","Sa","Su"]
                    Text {
                        required property var modelData
                        width: 32; horizontalAlignment: Text.AlignHCenter
                        text: modelData; color: Theme.pink
                        font.family: Theme.font; font.pixelSize: 11; font.bold: true
                    }
                }
            }

            // ── Day grid ───────────────────────────────────────────
            Grid {
                anchors.horizontalCenter: parent.horizontalCenter
                columns: 7
                Repeater {
                    // 42 cells (6 weeks). Compute starting Monday offset.
                    model: 42
                    delegate: Item {
                        required property int index
                        readonly property var first: pop.view
                        // JS getDay(): 0=Sun..6=Sat -> shift so Monday=0
                        readonly property int lead: (first.getDay() + 6) % 7
                        readonly property int dayNum: index - lead + 1
                        readonly property int daysInMonth:
                            new Date(first.getFullYear(), first.getMonth() + 1, 0).getDate()
                        readonly property bool inMonth: dayNum >= 1 && dayNum <= daysInMonth
                        readonly property bool isToday: inMonth
                            && pop.monthOffset === 0
                            && dayNum === pop.now.getDate()

                        width: 32; height: 30
                        Rectangle {
                            anchors.centerIn: parent
                            width: 26; height: 26; radius: 13
                            color: parent.isToday ? Theme.pink : "transparent"
                        }
                        Text {
                            anchors.centerIn: parent
                            visible: parent.inMonth
                            text: parent.dayNum
                            color: parent.isToday ? Theme.base : Theme.text
                            font.family: Theme.font; font.pixelSize: 12
                            font.bold: parent.isToday
                        }
                    }
                }
            }
        }
    }
}
