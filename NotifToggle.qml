import QtQuick
import QtQuick.Layouts
import Quickshell

// Bell button: opens the notification history. Right-click toggles do not disturb.
Pill {
    id: root
    property var bar
    property bool popupOpen: false
    hovered: hh.hovered || popupOpen
    onPopupOpenChanged: Notifs.panelOpen = popupOpen

    Icon {
        Layout.alignment: Qt.AlignVCenter
        text: Notifs.dnd ? "notifications_off" : Notifs.all.length > 0 ? "notifications_unread" : "notifications"
        color: Notifs.dnd ? Theme.subtext : root.hovered ? Theme.pinkHot : Theme.pink
    }

    HoverHandler { id: hh; cursorShape: Qt.PointingHandCursor }
    TapHandler { onTapped: root.popupOpen = !root.popupOpen }
    TapHandler {
        acceptedButtons: Qt.RightButton
        onTapped: Notifs.dnd = !Notifs.dnd
    }

    BarPopup {
        bar: root.bar
        open: root.popupOpen
        onDismissed: root.popupOpen = false
        implicitWidth: 400
        implicitHeight: 520

        ColumnLayout {
            anchors.fill: parent
            spacing: 10

            RowLayout {
                spacing: 12
                Text {
                    Layout.fillWidth: true
                    text: "Notifications"
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize
                }
                IconButton {
                    text: Notifs.dnd ? "do_not_disturb_on" : "do_not_disturb_off"
                    normalColor: Notifs.dnd ? Theme.pink : Theme.subtext
                    onClicked: Notifs.dnd = !Notifs.dnd
                }
                IconButton {
                    text: "clear_all"
                    normalColor: Theme.pink
                    enabled: Notifs.all.length > 0
                    onClicked: Notifs.clear()
                }
            }

            ListView {
                id: view
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: 6
                boundsBehavior: Flickable.StopAtBounds
                model: ScriptModel { values: Notifs.all }
                delegate: NotifCard {
                    required property var modelData
                    width: view.width
                    notif: modelData
                    bodyLines: 6
                }

                Text {
                    anchors.centerIn: parent
                    visible: view.count === 0
                    text: Notifs.dnd ? "Do not disturb is on" : "All caught up"
                    color: Theme.subtext
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize
                }
            }
        }
    }
}
