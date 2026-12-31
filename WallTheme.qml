pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

// Optional colors taken from the desktop wallpaper with matugen. While off, `colors` is
// empty and Theme.qml falls back to its own palette. Switch it from the launcher
// (type "theme") or with:  qs ipc call theme toggle
Singleton {
    id: root

    readonly property bool enabled: saved.enabled
    readonly property var colors: enabled ? JSON.parse(saved.colors) : ({})

    function toggle() {
        if (enabled) {
            saved.enabled = false;
            store.writeAdapter();
            Quickshell.execDetached(["hyprctl", "reload"]);   // window borders back to general.lua
        } else generate.running = true;                      // turns it on when done
    }

    function argb(alpha, hex) { return "#" + alpha + hex.slice(1); }

    function use(c) {
        const v = name => c[name].dark.color;
        saved.colors = JSON.stringify({
            base: v("surface"),
            panel: argb("b3", v("surface_container")),
            pill: argb("81", v("secondary_container")),
            pillHover: argb("7a", v("tertiary_container")),
            overlay: argb("cc", v("surface_container")),
            text: v("primary"),
            subtext: v("on_surface_variant"),
            cyan: v("primary"),
            blue: v("secondary_container"),
            pink: v("tertiary"),
            pinkHot: v("tertiary_container"),
            red: v("error"),
            primaryDim: v("primary_container")
        });
        saved.enabled = true;
        store.writeAdapter();
        borders();
    }

    // Window borders to match. Live only: general.lua is never changed.
    function borders() {
        if (!enabled) return;
        const c = colors, lua = list => list.map(h => `"rgba(${h.slice(1)}ff)"`).join(", ");
        Quickshell.execDetached(["hyprctl", "eval", `hl.config({ general = { col = {
            active_border = { colors = { ${lua([c.pink, c.pinkHot, c.primaryDim, c.pink])} }, angle = 0 },
            inactive_border = { colors = { ${lua([c.blue, c.primaryDim])} }, angle = 0 } } } })`]);
    }
    Component.onCompleted: borders()
    Connections {
        target: Hyprland
        function onRawEvent(event) { if (event.name === "configreloaded") root.borders(); }
    }

    Process {
        id: generate
        command: ["sh", "-c", `
            img=$(sed -n 's/^[[:space:]]*path[[:space:]]*=[[:space:]]*//p' "$HOME/.config/hypr/hyprpaper.conf" | head -n 1)
            exec matugen image "$img" --dry-run --json hex -m dark -t scheme-content --prefer saturation`]
        stdout: StdioCollector { id: output }
        stderr: StdioCollector { id: errors }
        onExited: (code) => {
            try { root.use(JSON.parse(output.text).colors); }
            catch (e) {
                console.warn("matugen failed:", code, errors.text || e);
                Quickshell.execDetached(["notify-send", "-a", "Theme", "Couldn't read the wallpaper colors", "Keeping the current theme."]);
            }
        }
    }

    FileView {
        id: store
        path: (Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share") + "/cynianel/palette.json"
        blockLoading: true
        printErrors: false
        JsonAdapter {
            id: saved
            property bool enabled: false
            property string colors: "{}"
        }
    }

    IpcHandler {
        target: "theme"
        function toggle(): void { root.toggle(); }
    }
}
