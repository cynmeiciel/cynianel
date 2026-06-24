import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

// Network status via nmcli polling. Click opens the connection editor; refresh every 5s.
RowLayout {
    id: root
    spacing: 6

    property string kind: "off"   // "wifi" | "ethernet" | "off"
    property int sig: 0
    property string label: ""

    function parse(out) {
        var parts = out.trim().split(/\s+/);
        root.kind = parts[0] || "off";
        root.sig = parseInt(parts[1] || "0");
        root.label = parts.slice(2).join(" ");
    }

    // Backend-agnostic (works with iwd, NetworkManager, networkd, …):
    // find the first UP interface with an address, classify by name, read
    // wifi link quality from /proc/net/wireless (column "link", out of 70).
    Process {
        id: proc
        command: ["sh", "-c",
            "dev=$(ip -br addr | awk '$1!=\"lo\" && $2==\"UP\" && $3!=\"\" {print $1; exit}'); " +
            "if [ -z \"$dev\" ]; then echo 'off 0'; exit 0; fi; " +
            "case \"$dev\" in " +
            "  w*) q=$(awk -v d=\"$dev:\" '$1==d {sub(/\\./,\"\",$3); print $3; exit}' /proc/net/wireless); " +
            "      p=$(( ${q:-0} * 100 / 70 )); [ $p -gt 100 ] && p=100; echo \"wifi $p $dev\" ;; " +
            "  *)  echo \"ethernet 100 $dev\" ;; " +
            "esac"]
        stdout: StdioCollector { onStreamFinished: root.parse(this.text) }
    }

    Timer {
        interval: 5000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: proc.running = true
    }

    Icon {
        Layout.alignment: Qt.AlignVCenter
        color: root.kind === "off" ? Theme.red : Theme.cyan
        text: root.kind === "ethernet" ? "lan"
            : root.kind === "off" ? "signal_wifi_off"
            : root.sig >= 70 ? "wifi"
            : root.sig >= 40 ? "wifi_2_bar" : "wifi_1_bar"
    }

    Text {
        Layout.alignment: Qt.AlignVCenter
        text: root.kind === "off" ? "off" : (root.kind === "wifi" ? root.sig + "%" : "wired")
        color: Theme.text
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
    }

    HoverHandler { cursorShape: Qt.PointingHandCursor }
    TapHandler {  // iwd front-end (iwgtk), fall back to iwctl in a terminal
        onTapped: Quickshell.execDetached(["sh", "-c", "iwgtk || kitty -e iwctl"])
    }
}
