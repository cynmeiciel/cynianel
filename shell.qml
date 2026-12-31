//@ pragma IconTheme Papirus-Dark
import Quickshell

ShellRoot {
    NotifPopups {}
    Osd {}
    Launcher {}

    // One Bar per connected monitor.
    Variants {
        model: Quickshell.screens
        Bar {}
    }
}
