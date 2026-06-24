import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower

// Battery via UPower. Colour shifts when low; green bolt when charging.
RowLayout {
    id: root
    spacing: 6

    readonly property var dev: UPower.displayDevice
    readonly property bool present: dev && dev.isLaptopBattery
    readonly property bool charging: !UPower.onBattery
    readonly property int pct: {
        if (!dev) return 0;
        var p = dev.percentage;
        return Math.round(p <= 1 ? p * 100 : p);
    }
    visible: present

    Icon {
        Layout.alignment: Qt.AlignVCenter
        color: root.charging ? Theme.green
            : root.pct <= 15 ? Theme.red
            : root.pct <= 30 ? Theme.yellow : Theme.cyan
        text: root.charging ? "battery_charging_full"
            : root.pct >= 95 ? "battery_full"
            : root.pct >= 80 ? "battery_6_bar"
            : root.pct >= 60 ? "battery_5_bar"
            : root.pct >= 45 ? "battery_4_bar"
            : root.pct >= 30 ? "battery_3_bar"
            : root.pct >= 15 ? "battery_2_bar"
            : root.pct >= 5  ? "battery_1_bar" : "battery_alert"
    }

    Text {
        Layout.alignment: Qt.AlignVCenter
        text: root.pct + "%"
        color: Theme.text
        font.family: Theme.font
        font.pixelSize: Theme.fontSize
    }
}
