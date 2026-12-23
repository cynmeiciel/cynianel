pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Notepad contents, shared by every bar and saved to disk shortly after each edit.
Singleton {
    id: root
    property string text: ""

    function edit(newText) {
        if (newText === text) return;
        text = newText;
        saveTimer.restart();
    }

    function flush() {
        if (!saveTimer.running) return;
        saveTimer.stop();
        file.setText(text);
    }

    Timer { id: saveTimer; interval: 400; onTriggered: file.setText(root.text) }

    FileView {
        id: file
        path: (Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share") + "/cynianel/notes.txt"
        blockLoading: true
        blockWrites: true
        printErrors: false   // the file doesn't exist until the first note
        onSaveFailed: (error) => console.warn("Notepad: could not save notes:", FileViewError.toString(error))
    }

    Component.onCompleted: text = file.text()
    Component.onDestruction: flush()
}
