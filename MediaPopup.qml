import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets

// Album art, full title, seek bar and visualizer for the current player.
BarPopup {
    id: root
    property var player
    readonly property bool playing: player?.isPlaying ?? false
    readonly property bool hasLength: (player?.lengthSupported ?? false) && player.length > 0

    implicitWidth: 360
    implicitHeight: 24 + 96 + 10 + 40 + 10 + (hasLength ? 17 + 10 : 0) + 40

    function clock(seconds) {
        const s = Math.max(0, Math.floor(seconds)), h = Math.floor(s / 3600);
        const mm = Math.floor(s / 60) % 60, ss = String(s % 60).padStart(2, "0");
        return h ? `${h}:${String(mm).padStart(2, "0")}:${ss}` : `${mm}:${ss}`;
    }

    // `position` isn't pushed by players, so poll it while visible.
    Timer {
        interval: 500; repeat: true
        running: root.open && root.playing
        onTriggered: root.player.positionChanged()
    }

    property var levels: []
    readonly property int bars: 32
    Process {
        running: root.open && root.playing
        command: ["sh", "-c", `exec cava -p /dev/stdin <<EOF
[general]
bars = ${root.bars}
framerate = 30
[output]
method = raw
raw_target = /dev/stdout
data_format = ascii
ascii_max_range = 100
channels = mono
EOF`]
        stdout: SplitParser { onRead: (line) => root.levels = line.split(";") }
        onRunningChanged: if (!running) root.levels = []
    }

    // Deliberately no QtQuick.Layouts in here. With values changing on every frame, a
    // layout can end up recalculating forever within one frame and hang the whole bar.
    Column {
        id: column
        width: root.implicitWidth - 24
        spacing: 10

        // ── Art + track ────────────────────────────────────────────
        Item {
            width: parent.width
            height: 96

            ClippingRectangle {
                id: art
                width: 96
                height: 96
                radius: 8
                color: Theme.pill
                Icon { anchors.centerIn: parent; text: "music_note"; font.pixelSize: 40; color: Theme.blue }
                Image {
                    anchors.fill: parent
                    source: root.player?.trackArtUrl ?? ""
                    sourceSize: Qt.size(192, 192)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }

            Column {
                anchors { left: art.right; leftMargin: 12; right: parent.right; verticalCenter: parent.verticalCenter }
                spacing: 3
                Text {
                    width: parent.width
                    text: root.player?.trackTitle ?? ""
                    textFormat: Text.PlainText
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                }
                Text {
                    width: parent.width
                    visible: text !== ""
                    text: root.player?.trackArtist ?? ""
                    textFormat: Text.PlainText
                    color: Theme.pink
                    font.family: Theme.font
                    font.pixelSize: 13
                    elide: Text.ElideRight
                }
                Text {
                    width: parent.width
                    visible: text !== ""
                    text: root.player?.trackAlbum ?? ""
                    textFormat: Text.PlainText
                    color: Theme.subtext
                    font.family: Theme.font
                    font.pixelSize: 12
                    elide: Text.ElideRight
                }
            }
        }

        // ── Visualizer ─────────────────────────────────────────────
        Item {
            id: visualizer
            readonly property real barWidth: (width - (root.bars - 1) * 3) / root.bars
            width: parent.width
            height: 40
            Repeater {
                model: root.bars
                Rectangle {
                    required property int index
                    readonly property real level: Number(root.levels[index] || 0) / 100
                    x: index * (visualizer.barWidth + 3)
                    anchors.bottom: parent.bottom
                    width: visualizer.barWidth
                    height: 2 + 38 * Math.min(1, level)
                    radius: 1
                    color: Qt.tint(Theme.cyan, Qt.rgba(Theme.pink.r, Theme.pink.g, Theme.pink.b, index / (root.bars - 1)))
                }
            }
        }

        // ── Seek bar ───────────────────────────────────────────────
        Item {
            visible: root.hasLength
            width: parent.width
            height: 17
            Text {
                id: elapsed
                anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                width: total.width
                text: root.clock(seek.pressed ? seek.fraction * root.player.length : root.player?.position ?? 0)
                color: Theme.subtext; font.family: Theme.font; font.pixelSize: 12
            }
            Item {
                anchors { left: elapsed.right; right: total.left; leftMargin: 10; rightMargin: 10; verticalCenter: parent.verticalCenter }
                height: 16
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width; height: 6; radius: 3
                    color: Theme.pill
                    Rectangle {
                        width: parent.width * (seek.pressed ? seek.fraction
                            : root.hasLength ? Math.max(0, Math.min(1, root.player.position / root.player.length)) : 0)
                        height: parent.height; radius: 3
                        color: Theme.pink
                    }
                }
                MouseArea {
                    id: seek
                    readonly property real fraction: Math.max(0, Math.min(1, mouseX / width))
                    anchors.fill: parent
                    enabled: root.player?.canSeek ?? false
                    cursorShape: Qt.PointingHandCursor
                    onReleased: root.player.position = fraction * root.player.length
                }
            }
            Text {
                id: total
                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                text: root.clock(root.player?.length ?? 0)
                color: Theme.subtext; font.family: Theme.font; font.pixelSize: 12
            }
        }

        // ── Controls ───────────────────────────────────────────────
        Item {
            width: parent.width
            height: 40
            IconButton { anchors { right: play.left; rightMargin: 24; verticalCenter: parent.verticalCenter } text: "skip_previous"; font.pixelSize: 28; enabled: root.player?.canGoPrevious ?? false; onClicked: root.player.previous() }
            IconButton { id: play; anchors.centerIn: parent; text: root.playing ? "pause" : "play_arrow"; font.pixelSize: 34; normalColor: Theme.pink; onClicked: root.player.togglePlaying() }
            IconButton { anchors { left: play.right; leftMargin: 24; verticalCenter: parent.verticalCenter } text: "skip_next"; font.pixelSize: 28; enabled: root.player?.canGoNext ?? false; onClicked: root.player.next() }
        }
    }
}
