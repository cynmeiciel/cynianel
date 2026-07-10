import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris

// Currently playing track via MPRIS. Left-click toggles play/pause, scroll skips tracks.
// Hidden when nothing is playing or paused.
RowLayout {
    id: root
    spacing: 6

    readonly property var player: {
        const vals = Mpris.players.values
        if (!vals) return null
        return vals.find(p => p.isPlaying) ?? vals.find(p => p.trackTitle) ?? null
    }

    visible: player !== null && (player.trackTitle ?? "") !== ""

    Icon {
        Layout.alignment: Qt.AlignVCenter
        text: root.player?.isPlaying ? "pause" : "play_arrow"
        color: Theme.cyan
    }

    Text {
        Layout.alignment: Qt.AlignVCenter
        Layout.maximumWidth: 400
        elide: Text.ElideRight
        text: {
            const p = root.player
            if (!p) return ""
            return [p.trackArtist, p.trackTitle].filter(s => s).join(" – ")
        }
        color: Theme.text
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
    }

    HoverHandler { cursorShape: Qt.PointingHandCursor }
    TapHandler {
        acceptedButtons: Qt.LeftButton
        onTapped: root.player?.togglePlaying()
    }
    TapHandler {
        acceptedButtons: Qt.MiddleButton
        onTapped: root.player?.next()
    }
    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: (e) => e.angleDelta.y > 0 ? root.player?.previous() : root.player?.next()
    }
}
