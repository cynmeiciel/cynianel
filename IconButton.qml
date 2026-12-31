import QtQuick

// Clickable icon. A MouseArea, so clicks don't also reach whatever is underneath.
Icon {
    id: root
    property color normalColor: Theme.cyan
    property color hoverColor: Theme.pinkHot
    signal clicked()

    color: area.containsMouse ? hoverColor : normalColor
    opacity: enabled ? 1 : 0.35

    MouseArea {
        id: area
        anchors.fill: parent
        anchors.margins: -4
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
