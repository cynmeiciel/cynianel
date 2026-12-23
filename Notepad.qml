import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

// Notepad button: click to toggle a small text editor under the bar. Esc closes it.
// It stays open when you click elsewhere, so you can copy things into it.
Pill {
    id: root
    property var bar
    property bool popupOpen: false
    hovered: hh.hovered || popupOpen

    onPopupOpenChanged: if (!popupOpen) Notes.flush()

    Icon {
        Layout.alignment: Qt.AlignVCenter
        text: "edit_note"
        color: root.hovered ? Theme.pinkHot : Theme.pink
    }

    HoverHandler { id: hh; cursorShape: Qt.PointingHandCursor }
    TapHandler { onTapped: root.popupOpen = !root.popupOpen }

    // A layer-shell window rather than a PopupWindow, because it needs keyboard focus.
    PanelWindow {
        screen: root.bar.screen
        visible: root.popupOpen
        anchors { top: true; right: true }
        margins { top: Theme.barMargin; right: Theme.barMargin }
        implicitWidth: 340
        implicitHeight: 300
        color: "transparent"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

        onVisibleChanged: if (visible) editor.forceActiveFocus()

        Rectangle {
            anchors.fill: parent
            radius: Theme.radius
            color: Theme.overlay
            border.width: 1
            border.color: Qt.rgba(Theme.pink.r, Theme.pink.g, Theme.pink.b, 0.25)

            Flickable {
                id: flick
                anchors.fill: parent
                anchors.margins: 12
                clip: true
                contentWidth: width
                contentHeight: editor.height
                boundsBehavior: Flickable.StopAtBounds

                TextEdit {
                    id: editor
                    width: flick.width
                    height: Math.max(flick.height, contentHeight)
                    focus: true
                    text: Notes.text
                    color: Theme.text
                    selectionColor: Theme.pink
                    selectedTextColor: Theme.base
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSize
                    wrapMode: TextEdit.Wrap
                    textFormat: TextEdit.PlainText
                    selectByMouse: true

                    onTextChanged: Notes.edit(text)
                    Keys.onEscapePressed: root.popupOpen = false

                    // Keep the cursor in view while typing.
                    onCursorRectangleChanged: {
                        const r = cursorRectangle;
                        if (r.y < flick.contentY) flick.contentY = r.y;
                        else if (r.y + r.height > flick.contentY + flick.height)
                            flick.contentY = r.y + r.height - flick.height;
                    }

                    // Typing breaks the `text` binding, so pick up edits made on another monitor here.
                    Connections {
                        target: Notes
                        function onTextChanged() {
                            if (editor.text !== Notes.text) editor.text = Notes.text;
                        }
                    }

                    Text {
                        visible: editor.text.length === 0
                        text: "Write something…"
                        color: Theme.subtext
                        font: editor.font
                    }
                }
            }
        }
    }
}
