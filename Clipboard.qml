import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

// Clipboard history button and picker. Type to search, ↑/↓ + Enter or click to copy,
// Shift+Delete removes an entry, Esc or clicking elsewhere closes it.
Pill {
    id: root
    property var bar
    readonly property bool popupOpen: Clip.openOn === bar.screen.name
    hovered: hh.hovered || popupOpen

    Icon {
        Layout.alignment: Qt.AlignVCenter
        text: "content_paste"
        color: root.hovered ? Theme.pinkHot : Theme.pink
    }

    HoverHandler { id: hh; cursorShape: Qt.PointingHandCursor }
    TapHandler { onTapped: Clip.toggle(root.bar.screen.name) }

    // The bar is part of the grab so that clicking the button closes the picker
    // instead of closing and immediately reopening it.
    HyprlandFocusGrab {
        active: root.popupOpen
        windows: [popup, root.bar]
        onCleared: Clip.close()
    }

    PanelWindow {
        id: popup
        screen: root.bar.screen
        visible: root.popupOpen
        anchors { top: true; right: true }
        margins { top: Theme.barMargin; right: Theme.barMargin }
        implicitWidth: 400
        implicitHeight: 460
        color: "transparent"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

        onVisibleChanged: if (visible) {
            search.text = "";
            view.currentIndex = 0;
            search.forceActiveFocus();
        }

        Rectangle {
            anchors.fill: parent
            radius: Theme.radius
            color: Theme.overlay
            border.width: 1
            border.color: Qt.rgba(Theme.pink.r, Theme.pink.g, Theme.pink.b, 0.25)

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 8

                // ── Search + clear all ─────────────────────────────
                RowLayout {
                    spacing: 8

                    Icon { text: "search"; color: Theme.subtext }

                    TextInput {
                        id: search
                        Layout.fillWidth: true
                        focus: true
                        clip: true
                        color: Theme.text
                        selectionColor: Theme.pink
                        selectedTextColor: Theme.base
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSize
                        selectByMouse: true

                        onTextChanged: view.currentIndex = 0
                        Keys.onPressed: (e) => {
                            const entry = view.shown[view.currentIndex];
                            if (e.key === Qt.Key_Escape) Clip.close();
                            else if (e.key === Qt.Key_Down) view.incrementCurrentIndex();
                            else if (e.key === Qt.Key_Up) view.decrementCurrentIndex();
                            else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) { if (entry) Clip.copy(entry); }
                            else if (e.key === Qt.Key_Delete && (e.modifiers & Qt.ShiftModifier)) { if (entry) view.remove(entry); }
                            else return;
                            e.accepted = true;
                        }

                        Text {
                            visible: search.text.length === 0
                            text: "Search clipboard…"
                            color: Theme.subtext
                            font: search.font
                        }
                    }

                    // Needs a second click within 3 s, since it can't be undone.
                    Text {
                        id: clear
                        property bool armed: false
                        visible: Clip.entries.length > 0
                        text: armed ? "Delete all?" : "Clear"
                        color: armed ? Theme.red : clearHover.hovered ? Theme.pinkHot : Theme.pink
                        font.family: Theme.font
                        font.pixelSize: 13
                        onVisibleChanged: armed = false

                        Timer { running: clear.armed; interval: 3000; onTriggered: clear.armed = false }
                        HoverHandler { id: clearHover; cursorShape: Qt.PointingHandCursor }
                        TapHandler {
                            onTapped: {
                                if (clear.armed) Clip.wipe();
                                clear.armed = !clear.armed;
                            }
                        }
                    }
                }

                // ── Entries ────────────────────────────────────────
                ListView {
                    id: view
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 4
                    boundsBehavior: Flickable.StopAtBounds
                    highlightMoveDuration: 80

                    readonly property var shown: {
                        const q = search.text.trim().toLowerCase();
                        return q ? Clip.entries.filter(e => e.label.toLowerCase().includes(q)) : Clip.entries;
                    }
                    model: shown

                    // Removing resets the model, so put the selection and scroll position back.
                    function remove(entry) {
                        const i = currentIndex, y = contentY;
                        Clip.remove(entry);
                        currentIndex = Math.max(0, Math.min(i, count - 1));
                        contentY = Math.max(0, Math.min(y, contentHeight - height));
                    }

                    delegate: Rectangle {
                        id: row
                        required property var modelData
                        required property int index
                        readonly property bool current: ListView.isCurrentItem

                        width: ListView.view.width
                        height: (modelData.image ? 100 : label.implicitHeight) + 14
                        radius: 6
                        color: current || rowHover.hovered ? Theme.pillHover : Theme.pill

                        HoverHandler { id: rowHover; cursorShape: Qt.PointingHandCursor }
                        TapHandler { onTapped: Clip.copy(row.modelData) }

                        Text {
                            id: label
                            visible: !row.modelData.image
                            anchors { left: parent.left; right: del.left; verticalCenter: parent.verticalCenter; leftMargin: 8; rightMargin: 6 }
                            text: row.modelData.label
                            textFormat: Text.PlainText
                            color: Theme.text
                            font.family: Theme.font
                            font.pixelSize: 13
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                        }

                        Image {
                            id: thumb
                            visible: row.modelData.image !== ""
                            anchors { left: parent.left; right: del.left; top: parent.top; bottom: parent.bottom; margins: 7 }
                            fillMode: Image.PreserveAspectFit
                            horizontalAlignment: Image.AlignLeft
                            asynchronous: true
                            sourceSize.height: 200
                        }

                        // Decode the thumbnail the first time its row scrolls into view.
                        Process {
                            running: row.modelData.image !== ""
                            command: ["sh", "-c",
                                'umask 077; mkdir -p "$1"; [ -s "$1/$2" ] || { cliphist decode "$2" > "$1/$2.tmp" && mv "$1/$2.tmp" "$1/$2"; }',
                                "sh", Clip.thumbDir, row.modelData.id]
                            onExited: (code) => { if (code === 0) thumb.source = "file://" + Clip.thumbDir + "/" + row.modelData.id; }
                        }

                        Icon {
                            id: del
                            anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
                            opacity: row.current || rowHover.hovered ? 1 : 0
                            text: "close"
                            font.pixelSize: 16
                            color: delHover.hovered ? Theme.red : Theme.subtext
                            HoverHandler { id: delHover }
                            TapHandler {
                                gesturePolicy: TapHandler.WithinBounds   // don't also copy the row
                                onTapped: view.remove(row.modelData)
                            }
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: view.count === 0
                        text: search.text ? "No matches" : "Nothing copied yet"
                        color: Theme.subtext
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSize
                    }
                }
            }
        }
    }
}
