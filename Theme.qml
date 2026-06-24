pragma Singleton
import QtQuick
import Quickshell

// Central theme: "Winter is Coming (Dark Blue)" — navy base, cyan + pink accents.
// Edit colors/sizes here; the whole bar updates live (Quickshell hot-reloads on save).
Singleton {
    // ── Base / surfaces ────────────────────────────────────────────
    readonly property color base:     "#011627"   // deep navy (screen/titlebar bg)
    readonly property color panel:    "#e6041d33"  // floating bar background (translucent navy)
    readonly property color pill:     "#33063e66"  // grouped widget background
    readonly property color pillHover:"#55063e66"  // widget hover
    readonly property color overlay:  "#f2032138"  // popups (calendar etc.)

    // ── Text ───────────────────────────────────────────────────────
    readonly property color text:     "#d6f5ff"
    readonly property color subtext:  "#7fa6c4"   // muted/inactive

    // ── Accents ────────────────────────────────────────────────────
    readonly property color cyan:     "#00e1ff"
    readonly property color blue:     "#1e8bff"
    readonly property color pink:     "#ff8ba8"
    readonly property color pinkHot:  "#ff7a9b"
    readonly property color red:      "#ff5277"
    readonly property color green:    "#5ef5c0"
    readonly property color yellow:   "#ffd58e"

    // ── Geometry ───────────────────────────────────────────────────
    readonly property int   barHeight:   38
    readonly property int   barMargin:    8   // gap from screen edges (floating look)
    readonly property int   gap:          8   // gap between pill groups
    readonly property int   radius:      14
    readonly property int   pillRadius:  11
    readonly property int   padding:     10

    // ── Fonts ──────────────────────────────────────────────────────
    readonly property string font:   "JetBrainsMono Nerd Font"
    readonly property string icons:  "Material Symbols Rounded"
    readonly property int    fontSize:  13
    readonly property int    iconSize:  17
}
