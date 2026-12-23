import QtQuick
import QtQuick.Layouts

// Text in a slot sized for its widest possible value, so the layout around it
// never moves when the value changes. List the candidates in `samples`.
Text {
    id: root
    property var samples: ["100", "88%"]

    // "100" drops its % sign so that it fits in the two-digit slot.
    function percent(n) { return n >= 100 ? "100" : n + "%"; }

    Layout.alignment: Qt.AlignVCenter
    Layout.preferredWidth: Math.ceil(sizer.implicitWidth)
    horizontalAlignment: Text.AlignLeft
    color: Theme.text
    font.family: Theme.font
    font.pixelSize: Theme.fontSize
    font.features: ({ "tnum": 1 })   // equal-width digits

    // Hidden, one sample per line: its implicit width is that of the widest sample.
    Text { id: sizer; visible: false; font: root.font; text: root.samples.join("\n") }
}
