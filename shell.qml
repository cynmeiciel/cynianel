//
//  Quickshell config — floating top panel for Hyprland
//  Theme: "Winter is Coming" (navy + cyan + pink). Edit Theme.qml to recolor.
//
//  Run:        qs              (uses this file automatically)
//  Reload:     just save any file — Quickshell hot-reloads.
//
import Quickshell

ShellRoot {
    // One Bar per connected monitor.
    Variants {
        model: Quickshell.screens
        Bar {}
    }
}
