import QtQuick

// Material Symbols Rounded icon via ligature, e.g.  Icon { text: "wifi" }
// `color` is Text's built-in property — set it directly on usage.
Text {
    color: Theme.text
    font.family: Theme.icons
    font.pixelSize: Theme.iconSize
    verticalAlignment: Text.AlignVCenter
    horizontalAlignment: Text.AlignHCenter
    renderType: Text.NativeRendering
}
