pragma Singleton
import QtQuick
import Quickshell

// Central theme: "Winter is Coming (Dark Blue)" — navy base, cyan + pink accents.
// Edit colors/sizes here; the whole bar updates live (Quickshell hot-reloads on save).
Singleton {
    // ── Base / surfaces ────────────────────────────────────────────
    readonly property color base:     "#011627"   // deep navy (screen/titlebar bg)
    readonly property color panel:    "#e6041d33"  // floating bar background (translucent navy)
    readonly property color pill:     '#81063e66'  // grouped widget background
    readonly property color pillHover:'#7ae06699'  // widget hover
    readonly property color overlay:  "#f2032138"  // popups (calendar etc.)

    // ── Text ───────────────────────────────────────────────────────
    readonly property color text:     '#00e1ff'
    readonly property color subtext:  "#7fa6c4"   // muted/inactive

    // ── Accents ────────────────────────────────────────────────────
    readonly property color cyan:     "#00e1ff"
    readonly property color blue:     '#166888'
    readonly property color pink:     "#ff8ba8"
    readonly property color pinkHot:  "#ff7a9b"
    readonly property color red:      "#ff5277"
    readonly property color green:    "#5ef5c0"
    readonly property color yellow:   "#ffd58e"

    // ── Geometry ───────────────────────────────────────────────────
    readonly property int   barHeight:   42
    readonly property int   barMargin:   2   // gap from screen edges (floating look)
    readonly property int   gap:         10   // gap between pill groups
    readonly property int   radius:      10
    readonly property int   pillRadius:  10
    readonly property int   padding:     6

    // ── Fonts ──────────────────────────────────────────────────────
    readonly property string font:   "Nunito Heavy"
    readonly property string icons:  "Material Symbols Rounded"
    readonly property int    fontSize:  15
    readonly property int    iconSize:  20
}
