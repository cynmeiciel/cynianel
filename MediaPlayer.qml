import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris

// Currently playing track via MPRIS. Hidden when nothing is playing or paused.
// Click the track to open MediaPopup.
// Layout mirrors ClockWidget: buttons | divider | track text, all inside a Pill.
Pill {
    id: root
    property var bar
    property bool popupOpen: false

    // The playing one, else the last one that played, else any with a track.
    readonly property var playing: Mpris.players.values.find(p => p.isPlaying) ?? null
    property var lastPlayed: null
    onPlayingChanged: if (playing) lastPlayed = playing
    readonly property var player: playing
        ?? Mpris.players.values.find(p => p === lastPlayed)
        ?? Mpris.players.values.find(p => p.trackTitle) ?? null

    visible: player !== null && (player.trackTitle ?? "") !== ""

    // // Playback buttons
    // Icon {
    //     Layout.alignment: Qt.AlignVCenter
    //     text: "skip_previous"
    //     color: Theme.cyan
    //     TapHandler { onTapped: root.player?.previous() }
    // }

    // Icon {
    //     Layout.alignment: Qt.AlignVCenter
    //     text: root.player?.isPlaying ? "pause" : "play_arrow"
    //     color: Theme.cyan
    //     TapHandler { onTapped: root.player?.togglePlaying() }
    // }

    // Icon {
    //     Layout.alignment: Qt.AlignVCenter
    //     text: "skip_next"
    //     color: Theme.cyan
    //     TapHandler { onTapped: root.player?.next() }
    // }

    // // Divider
    // Rectangle {
    //     Layout.alignment: Qt.AlignVCenter
    //     implicitWidth: 1
    //     implicitHeight: 14
    //     color: Qt.rgba(Theme.text.r, Theme.text.g, Theme.text.b, 0.2)
    // }

    // Track info
    Text {
        Layout.alignment: Qt.AlignVCenter
        Layout.preferredWidth: 285
        elide: Text.ElideRight
        text: {
            const p = root.player
            if (!p) return ""
            return [p.trackArtist, p.trackTitle].filter(s => s).join(" – ")
        }
        horizontalAlignment: Text.AlignHCenter
        TapHandler { margin: 6; onTapped: root.popupOpen = !root.popupOpen }

        color: Theme.text
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
    }

    HoverHandler { cursorShape: Qt.PointingHandCursor }
    onVisibleChanged: if (!visible) popupOpen = false

    MediaPopup {
        bar: root.bar
        under: root
        player: root.player
        open: root.popupOpen
        onDismissed: root.popupOpen = false
    }
}
