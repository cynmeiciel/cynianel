import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications

// One notification. Click to open it, ✕ or right-click to dismiss.
Rectangle {
    id: root
    required property var notif
    property int bodyLines: 3
    readonly property bool critical: notif?.urgency === NotificationUrgency.Critical
    readonly property bool hovered: hover.hovered

    implicitHeight: row.implicitHeight + 20
    radius: Theme.radius
    color: hovered ? Theme.pillHover : Theme.pill
    border.width: critical ? 2 : 0
    border.color: Theme.red

    HoverHandler { id: hover }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: (e) => e.button === Qt.RightButton ? root.notif.dismiss() : Notifs.activate(root.notif)
    }

    RowLayout {
        id: row
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 10 }
        spacing: 10

        // Picture sent with the notification, else the app's icon, else a bell.
        Item {
            id: art
            Layout.alignment: Qt.AlignTop
            implicitWidth: 40
            implicitHeight: 40

            readonly property string source: {
                const n = root.notif;
                if (!n) return "";
                // Icon names can arrive as the image too; those may be missing from the theme.
                const named = n.image.match(/^image:\/\/icon\/([^?]+)/);
                if (named) return Quickshell.iconPath(named[1], true);
                if (n.image) return n.image;
                if (n.appIcon.startsWith("/") || n.appIcon.startsWith("file:")) return n.appIcon.replace(/^\//, "file:///");
                const name = n.appIcon || DesktopEntries.heuristicLookup(n.desktopEntry || n.appName)?.icon || "";
                return name ? Quickshell.iconPath(name, true) : "";
            }

            ClippingRectangle {
                anchors.fill: parent
                radius: 8
                color: "transparent"
                visible: picture.status === Image.Ready
                Image {
                    id: picture
                    anchors.fill: parent
                    source: art.source
                    sourceSize: Qt.size(80, 80)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }
            Icon {
                anchors.centerIn: parent
                visible: picture.status !== Image.Ready
                text: root.critical ? "warning" : "notifications"
                font.pixelSize: 28
                color: root.critical ? Theme.red : Theme.pink
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            RowLayout {
                spacing: 6
                Text {
                    Layout.fillWidth: true
                    text: [root.notif?.appName, Notifs.time(root.notif ?? {})].filter(s => s).join("  ·  ")
                    textFormat: Text.PlainText
                    color: Theme.subtext
                    font.family: Theme.font
                    font.pixelSize: 11
                    elide: Text.ElideRight
                }
                IconButton {
                    text: "close"
                    font.pixelSize: 16
                    normalColor: Theme.subtext
                    hoverColor: Theme.red
                    onClicked: root.notif.dismiss()
                }
            }

            Text {
                Layout.fillWidth: true
                text: root.notif?.summary ?? ""
                textFormat: Text.PlainText
                color: root.critical ? Theme.red : Theme.text
                font.family: Theme.font
                font.pixelSize: Theme.fontSize
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                visible: text !== ""
                // Basic markup is allowed, but never let a notification load images.
                text: (root.notif?.body ?? "").trim().replace(/<img[^>]*>/gi, "").replace(/\n/g, "<br>")
                textFormat: Text.StyledText
                color: Theme.subtext
                linkColor: Theme.pink
                font.family: Theme.font
                font.pixelSize: 13
                wrapMode: Text.Wrap
                maximumLineCount: root.bodyLines
                elide: Text.ElideRight
            }

            Flow {
                Layout.fillWidth: true
                Layout.topMargin: 4
                spacing: 6
                visible: buttons.count > 0

                Repeater {
                    id: buttons
                    model: (root.notif?.actions ?? []).filter(a => a.identifier !== "default" && a.text)

                    Rectangle {
                        id: button
                        required property var modelData
                        width: buttonText.implicitWidth + 20
                        height: 26
                        radius: 6
                        color: buttonArea.containsMouse ? Theme.pink : Theme.blue
                        Text {
                            id: buttonText
                            anchors.centerIn: parent
                            text: button.modelData.text
                            textFormat: Text.PlainText
                            color: buttonArea.containsMouse ? Theme.base : Theme.text
                            font.family: Theme.font
                            font.pixelSize: 12
                        }
                        MouseArea {
                            id: buttonArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: button.modelData.invoke()
                        }
                    }
                }
            }
        }
    }
}
