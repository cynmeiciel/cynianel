import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import "calc.js" as Calc

// App launcher, calculator and clipboard search. Start with ";" for clipboard only.
// Opened by a keybind:  qs ipc call launcher toggle
PanelWindow {
    id: root
    property bool open: false

    IpcHandler {
        target: "launcher"
        function toggle(): void { root.open ? root.close() : root.show(); }
    }

    function show() {
        screen = Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0];
        search.text = "";
        Clip.refresh();
        open = true;
        view.currentIndex = 0;
        view.positionViewAtBeginning();
        search.forceActiveFocus();
    }
    function close() { open = false; }

    visible: open
    anchors.top: true
    margins.top: 180
    exclusionMode: ExclusionMode.Ignore
    implicitWidth: 560
    implicitHeight: 460
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    HyprlandFocusGrab {
        active: root.open
        windows: [root]
        onCleared: root.close()
    }

    // ── How often each app was launched, to list favourites first ──
    FileView {
        id: usageFile
        path: (Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share") + "/cynianel/launcher.json"
        blockLoading: true
        printErrors: false
        JsonAdapter { id: saved; property string usage: "{}" }
    }
    readonly property var usage: JSON.parse(saved.usage)

    function launch(app) {
        saved.usage = JSON.stringify(Object.assign({}, usage, { [app.id]: (usage[app.id] ?? 0) + 1 }));
        usageFile.writeAdapter();
        if (app.runInTerminal)
            Quickshell.execDetached(["kitty", ...(app.workingDirectory ? ["--directory", app.workingDirectory] : []), "-e", ...app.command]);
        else app.execute();
    }

    // ── Search ─────────────────────────────────────────────────────
    // Ignore case and accents, so "tieng viet" finds "Tiếng Việt".
    function fold(s) {
        return s.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/đ/g, "d");
    }

    readonly property var apps: DesktopEntries.applications.values.filter(a => !a.noDisplay).map(a => ({
        app: a,
        name: fold(a.name),
        other: fold([a.genericName, ...(a.keywords ?? []), a.id].join(" "))
    }))

    function score(a, q) {
        if (a.name === q) return 120;
        if (a.name.startsWith(q)) return 100;
        if (a.name.split(/[\s\-_.]+/).some(w => w.startsWith(q))) return 80;
        if (a.name.includes(q)) return 60;
        if (a.other.includes(q)) return 40;
        let i = 0;   // letters in order, e.g. "vsc" for Visual Studio Code
        for (const c of a.name) if (c === q[i]) i++;
        return q.length > 1 && i === q.length ? 20 : 0;
    }

    function iconSource(name) {
        return !name ? "" : name.startsWith("/") ? "file://" + name : Quickshell.iconPath(name, true);
    }

    readonly property var results: {
        if (!open) return [];
        const raw = search.text.trim();
        const clipOnly = raw.startsWith(";");
        const q = fold(clipOnly ? raw.slice(1).trim() : raw);
        const out = [];

        if (!clipOnly) {
            const value = Calc.evaluate(raw);
            if (value) out.push({ title: value, detail: "Copy result", glyph: "calculate",
                run: () => Quickshell.execDetached(["wl-copy", "--type", "text/plain", "--", value]) });

            const found = [];
            for (const a of apps) {
                const s = q ? score(a, q) : 1;
                const used = usage[a.app.id] ?? 0;
                if (s > 0) found.push({ a: a, rank: q ? s + Math.min(used, 15) : used });
            }
            found.sort((x, y) => y.rank - x.rank || x.a.name.localeCompare(y.a.name));
            for (const f of found) {
                const app = f.a.app;
                out.push({ title: app.name, detail: app.comment || app.genericName, icon: iconSource(app.icon), glyph: "apps", run: () => launch(app) });
            }

            if (q.length > 2 && ["theme", "wallpaper"].some(w => w.startsWith(q)))
                out.unshift({ title: WallTheme.enabled ? "Theme: back to Winter" : "Theme: use wallpaper colors",
                    detail: WallTheme.enabled ? "Navy, cyan and pink" : "Colors picked from the desktop wallpaper", glyph: "palette", run: () => WallTheme.toggle() });
        }

        if (clipOnly || q.length > 1) {
            const clips = Clip.entries.filter(e => fold(e.label).includes(q));
            for (const e of clipOnly ? clips : clips.slice(0, 4))
                out.push({ title: e.label, detail: "Copy from clipboard history", glyph: e.image ? "image" : "content_paste", run: () => Clip.copy(e) });
        }
        return out;
    }

    function activate(item) {
        if (!item) return;
        close();
        item.run();
    }

    // ── Window ─────────────────────────────────────────────────────
    Rectangle {
        anchors.fill: parent
        radius: Theme.radius
        color: Theme.overlay
        border.width: 2
        border.color: Theme.pink

        Icon {
            id: glass
            anchors { left: parent.left; leftMargin: 18; verticalCenter: search.verticalCenter }
            text: "search"
            font.pixelSize: 24
            color: Theme.pink
        }

        TextInput {
            id: search
            anchors { left: glass.right; right: parent.right; top: parent.top; leftMargin: 10; rightMargin: 18; topMargin: 16 }
            height: 28
            verticalAlignment: TextInput.AlignVCenter
            focus: true
            clip: true
            color: Theme.text
            selectionColor: Theme.pink
            selectedTextColor: Theme.base
            font.family: Theme.font
            font.pixelSize: 18
            onTextChanged: { view.currentIndex = 0; view.positionViewAtBeginning(); }

            Keys.onPressed: (e) => {
                if (e.key === Qt.Key_Escape) root.close();
                else if (e.key === Qt.Key_Down || e.key === Qt.Key_Tab) view.incrementCurrentIndex();
                else if (e.key === Qt.Key_Up || e.key === Qt.Key_Backtab) view.decrementCurrentIndex();
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) root.activate(root.results[view.currentIndex]);
                else return;
                e.accepted = true;
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                visible: search.text.length === 0
                text: "Search apps, calculate, ; for clipboard"
                color: Theme.subtext
                font: search.font
            }
        }

        ListView {
            id: view
            anchors { left: parent.left; right: parent.right; top: search.bottom; bottom: parent.bottom; margins: 12 }
            clip: true
            spacing: 4
            boundsBehavior: Flickable.StopAtBounds
            highlightMoveDuration: 80
            model: root.results

            delegate: Rectangle {
                id: row
                required property var modelData
                required property int index
                width: view.width
                height: 46
                radius: 6
                color: ListView.isCurrentItem || area.containsMouse ? Theme.pillHover : Theme.pill

                Image {
                    id: picture
                    anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
                    width: 28; height: 28
                    source: row.modelData.icon ?? ""
                    sourceSize: Qt.size(56, 56)
                    asynchronous: true
                }
                Icon {
                    anchors.centerIn: picture
                    visible: picture.status !== Image.Ready && picture.status !== Image.Loading
                    text: row.modelData.glyph
                    font.pixelSize: 24
                    color: Theme.pink
                }

                Column {
                    anchors { left: picture.right; right: parent.right; leftMargin: 12; rightMargin: 10; verticalCenter: parent.verticalCenter }
                    Text {
                        width: parent.width
                        text: row.modelData.title
                        textFormat: Text.PlainText
                        color: Theme.text
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSize
                        maximumLineCount: 1
                        elide: Text.ElideRight
                    }
                    Text {
                        width: parent.width
                        visible: text !== ""
                        text: row.modelData.detail ?? ""
                        textFormat: Text.PlainText
                        color: Theme.subtext
                        font.family: Theme.font
                        font.pixelSize: 11
                        maximumLineCount: 1
                        elide: Text.ElideRight
                    }
                }

                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.activate(row.modelData)
                }
            }

            Text {
                anchors.centerIn: parent
                visible: view.count === 0
                text: "No matches"
                color: Theme.subtext
                font.family: Theme.font
                font.pixelSize: Theme.fontSize
            }
        }
    }
}
