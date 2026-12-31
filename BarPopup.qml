import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

// Framed panel under the bar. Esc or clicking elsewhere emits dismissed().
// Sits in the right corner, or centered under `under` if that is set.
PanelWindow {
    id: root
    required property var bar
    property bool open: false
    property Item under: null
    default property alias content: body.data
    signal dismissed()

    screen: bar.screen
    visible: open
    anchors { top: true; right: true }
    margins {
        top: Theme.barMargin
        right: {
            // `open` is read so that this is worked out again on every opening.
            if (!open || !under) return Theme.barMargin;
            const center = under.mapToItem(null, 0, 0).x + under.width / 2;
            return Theme.barMargin + Math.max(0, bar.width - center - implicitWidth / 2);
        }
    }
    color: "transparent"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    // The bar is included so that its button can close the popup itself.
    HyprlandFocusGrab {
        active: root.open
        windows: [root, root.bar]
        onCleared: root.dismissed()
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.radius
        color: Theme.overlay
        border.width: 1
        border.color: Qt.rgba(Theme.pink.r, Theme.pink.g, Theme.pink.b, 0.25)

        FocusScope {
            id: body
            anchors.fill: parent
            anchors.margins: 12
            focus: true
            Keys.onEscapePressed: root.dismissed()
        }
    }
}
