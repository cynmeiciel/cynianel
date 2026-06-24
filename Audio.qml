import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire

// Volume: scroll to adjust, click to mute, right-click opens pavucontrol.
RowLayout {
    id: root
    spacing: 6

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool muted: sink && sink.audio ? sink.audio.muted : false
    readonly property int vol: sink && sink.audio ? Math.round(sink.audio.volume * 100) : 0

    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }

    Icon {
        Layout.alignment: Qt.AlignVCenter
        color: root.muted ? Theme.red : Theme.cyan
        text: root.muted ? "volume_off"
            : root.vol === 0 ? "volume_mute"
            : root.vol < 50 ? "volume_down" : "volume_up"
    }

    Text {
        Layout.alignment: Qt.AlignVCenter
        text: root.muted ? "muted" : root.vol + "%"
        color: Theme.text
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
    }

    HoverHandler { cursorShape: Qt.PointingHandCursor }
    TapHandler {
        acceptedButtons: Qt.LeftButton
        onTapped: if (root.sink && root.sink.audio) root.sink.audio.muted = !root.sink.audio.muted
    }
    TapHandler {
        acceptedButtons: Qt.RightButton
        onTapped: Quickshell.execDetached(["pavucontrol"])
    }
    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: (e) => {
            if (!root.sink || !root.sink.audio) return;
            var step = (e.angleDelta.y > 0 ? 0.05 : -0.05);
            root.sink.audio.muted = false;
            root.sink.audio.volume = Math.max(0, Math.min(1, root.sink.audio.volume + step));
        }
    }
}
