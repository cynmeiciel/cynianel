import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray

// System tray. Left-click activates, middle = secondary, right = context menu.
Pill {
    id: root
    spacing: 5

    // Room for `slots` icons; only grows if more than that are running.
    readonly property int slots: 5
    readonly property int shown: Math.max(slots, SystemTray.items.values.length)
    fixedWidth: shown * 18 + (shown - 1) * spacing + Theme.padding * 3

    Repeater {
        model: SystemTray.items

        Item {
            id: entry
            required property var modelData
            Layout.alignment: Qt.AlignVCenter
            implicitWidth: 18
            implicitHeight: 18

            Image {
                id: img
                anchors.centerIn: parent
                width: 18; height: 18
                source: entry.modelData.icon
                sourceSize.width: 18
                sourceSize.height: 18
                smooth: true
                fillMode: Image.PreserveAspectFit
            }

            QsMenuAnchor {
                id: menu
                menu: entry.modelData.menu
                anchor.item: img
                anchor.rect.y: img.height + 6
            }

            HoverHandler { cursorShape: Qt.PointingHandCursor }
            TapHandler {
                acceptedButtons: Qt.LeftButton
                onTapped: entry.modelData.activate()
            }
            TapHandler {
                acceptedButtons: Qt.MiddleButton
                onTapped: entry.modelData.secondaryActivate()
            }
            TapHandler {
                acceptedButtons: Qt.RightButton
                onTapped: {
                    if (entry.modelData.hasMenu) menu.open();
                    else entry.modelData.secondaryActivate();
                }
            }
        }
    }
}
