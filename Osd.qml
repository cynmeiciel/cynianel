import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire

// Volume / brightness indicator, shown briefly at the bottom of the focused monitor.
PanelWindow {
    id: root

    property string kind: "volume"   // "volume" | "brightness"
    property bool shown: false
    property bool ready: false       // ignore the values that arrive while starting up

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property real volume: sink?.audio?.volume ?? 0
    property string backlight: ""
    property real maxBrightness: 0
    property real brightness: 0

    readonly property real value: kind === "volume" ? volume : brightness
    readonly property bool off: kind === "volume" && muted

    function show(what) {
        if (!ready) return;
        kind = what;
        shown = true;
        hide.restart();
    }

    onVolumeChanged: show("volume")
    onMutedChanged: show("volume")
    onBrightnessChanged: show("brightness")
    onSinkChanged: { ready = false; settle.restart(); }   // a new device isn't a volume change

    PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
    Timer { id: settle; interval: 1000; running: true; onTriggered: root.ready = true }
    Timer { id: hide; interval: 1500; onTriggered: root.shown = false }

    // First backlight device, if there is one.
    Process {
        running: true
        command: ["sh", "-c", 'for d in /sys/class/backlight/*; do [ -e "$d/brightness" ] && echo "$d $(cat "$d/max_brightness")" && break; done']
        stdout: StdioCollector {
            onStreamFinished: {
                const [path, max] = this.text.trim().split(" ");
                if (!max) return;
                root.maxBrightness = Number(max);
                root.backlight = path;
            }
        }
    }
    FileView {
        path: root.backlight ? root.backlight + "/brightness" : ""
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.brightness = Number(text()) / root.maxBrightness
    }

    visible: shown || pill.opacity > 0
    anchors.bottom: true
    margins.bottom: 70
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: 280
    implicitHeight: 46
    color: "transparent"
    mask: Region {}   // clicks pass through
    WlrLayershell.layer: WlrLayer.Overlay

    Rectangle {
        id: pill
        anchors.fill: parent
        radius: height / 2
        color: Theme.overlay
        border.width: 2
        border.color: Theme.pink
        opacity: root.shown ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 180 } }

        Icon {
            id: icon
            anchors { left: parent.left; leftMargin: 16; verticalCenter: parent.verticalCenter }
            color: root.off ? Theme.red : Theme.cyan
            text: root.kind === "brightness" ? "brightness_6"
                : root.off ? "volume_off"
                : root.value < 0.005 ? "volume_mute"
                : root.value < 0.5 ? "volume_down" : "volume_up"
        }

        Rectangle {
            anchors { left: icon.right; right: percent.left; leftMargin: 12; rightMargin: 12; verticalCenter: parent.verticalCenter }
            height: 8
            radius: 4
            color: Theme.pill
            Rectangle {
                width: parent.width * Math.min(1, root.value)
                height: parent.height
                radius: 4
                color: root.off ? Theme.subtext : root.value > 1.005 ? Theme.yellow : Theme.pink
                Behavior on width { NumberAnimation { duration: 100 } }
            }
        }

        Text {
            id: percent
            anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
            width: 42
            horizontalAlignment: Text.AlignRight
            text: Math.round(root.value * 100) + "%"
            color: Theme.text
            font.family: Theme.font
            font.pixelSize: Theme.fontSize
        }
    }
}
