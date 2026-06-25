import QtQuick
import QtQuick.Layouts

// Rounded translucent container that groups widgets in a horizontal layout.
Rectangle {
    id: root
    default property alias content: layout.data
    property int spacing: 8
    property bool hovered: hov.hovered

    radius: Theme.pillRadius
    border.color: Theme.blue
    color: hovered ? Theme.pillHover : Theme.pill
    implicitWidth: layout.implicitWidth + Theme.padding * 3
    implicitHeight: Theme.barHeight - Theme.gap
    Behavior on color { ColorAnimation { duration: 120 } }

    HoverHandler { id: hov }

    RowLayout {
        id: layout
        anchors.centerIn: parent
        spacing: root.spacing
    }
}
