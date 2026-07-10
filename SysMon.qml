import QtQuick
import QtQuick.Layouts
import Quickshell.Io

// CPU and RAM usage, polled every 2 s via /proc/stat and /proc/meminfo.
// Color shifts yellow at 50 %, red at 80 %.
RowLayout {
    id: root
    spacing: 6

    property int cpu: 0
    property int ram: 0
    property double prevTotal: 0
    property double prevIdle: 0

    function accent(pct) {
        return pct >= 80 ? Theme.red : pct >= 50 ? Theme.yellow : Theme.cyan
    }

    FileView { id: fStat;    path: "/proc/stat" }
    FileView { id: fMeminfo; path: "/proc/meminfo" }

    Timer {
        interval: 2000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: {
            fStat.reload()
            fMeminfo.reload()

            const cpuLine = fStat.text().match(/^cpu\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)/)
            if (cpuLine) {
                const s = cpuLine.slice(1).map(Number)
                const total = s.reduce((a, b) => a + b, 0)
                const idle  = s[3]
                const dt = total - root.prevTotal
                const di = idle  - root.prevIdle
                if (dt > 0) root.cpu = Math.round((1 - di / dt) * 100)
                root.prevTotal = total
                root.prevIdle  = idle
            }

            const mem   = fMeminfo.text()
            const total = Number(mem.match(/MemTotal:\s*(\d+)/)?.[1] ?? 1)
            const avail = Number(mem.match(/MemAvailable:\s*(\d+)/)?.[1] ?? 0)
            root.ram = Math.round((total - avail) / total * 100)
        }
    }

    Icon {
        Layout.alignment: Qt.AlignVCenter
        text: "planner_review"
        color: root.accent(root.cpu)
    }
    Text {
        Layout.alignment: Qt.AlignVCenter
        text: root.cpu + "%"
        color: root.accent(root.cpu)
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
    }

    Icon {
        Layout.alignment: Qt.AlignVCenter
        text: "memory"
        color: root.accent(root.ram)
    }
    Text {
        Layout.alignment: Qt.AlignVCenter
        text: root.ram + "%"
        color: root.accent(root.ram)
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
    }
}
