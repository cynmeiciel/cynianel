pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// Clipboard history, read from cliphist. The entries are recorded by the two
// `wl-paste --watch` lines in ~/.config/hypr/hyprland/execs.lua.
// Toggle from a keybind with:  qs ipc call clipboard toggle
Singleton {
    id: root

    property string openOn: ""   // name of the screen whose picker is open, "" = closed
    property var entries: []     // [{ id, text, image, label }], newest first

    // Decoded thumbnails. Lives in memory (tmpfs), so it's gone after logout.
    readonly property string thumbDir: Quickshell.env("XDG_RUNTIME_DIR") + "/cynianel-clip"

    function toggle(screenName) {
        if (openOn === screenName) { close(); return; }
        openOn = screenName;
        refresh();
    }
    function close() { openOn = ""; }
    function refresh() { list.running = true; }

    function copy(entry) {
        // Explicit types, otherwise wl-copy may guess e.g. JSON and offer only that.
        const type = entry.image ? "image/" + entry.image : entry.binary ? "" : "text/plain";
        Quickshell.execDetached(["sh", "-c",
            'cliphist decode "$1" | wl-copy ${2:+--type "$2"}', "sh", entry.id, type]);
        close();
    }

    function remove(entry) {
        entries = entries.filter(e => e.id !== entry.id);
        Quickshell.execDetached(["sh", "-c",
            'printf "%s\\t" "$1" | cliphist delete; rm -f "$2/$1"', "sh", entry.id, thumbDir]);
    }

    function wipe() {
        entries = [];
        Quickshell.execDetached(["sh", "-c", 'cliphist wipe; rm -rf "$1"', "sh", thumbDir]);
    }

    function parse(out) {
        entries = out.split("\n").filter(l => l.includes("\t")).map(line => {
            const tab = line.indexOf("\t");
            const text = line.slice(tab + 1);
            const bin = text.match(/^\[\[ binary data (.+?)(?: (\w+) (\d+x\d+))? \]\]$/);
            return {
                id: line.slice(0, tab),
                text: text,
                binary: !!bin,
                image: bin?.[2] ?? "",
                label: !bin ? text : bin[2] ? `${bin[2]} image  ${bin[3]}  ${bin[1]}` : `binary data  ${bin[1]}`
            };
        });
    }

    Process {
        id: list
        // Long previews so that search can look further into each entry.
        command: ["cliphist", "-preview-width", "500", "list"]
        stdout: StdioCollector { onStreamFinished: root.parse(this.text) }
    }

    IpcHandler {
        target: "clipboard"
        function toggle(): void {
            root.toggle(root.openOn || (Hyprland.focusedMonitor?.name ?? Quickshell.screens[0].name));
        }
    }
}
