pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

// Notification daemon. Everything received stays in `all` until dismissed;
// `popups` are the ones currently shown on screen.
Singleton {
    id: root

    readonly property var all: [...server.trackedNotifications.values].reverse()   // newest first
    readonly property var popups: all.filter(n => popupIds.includes(n.id))
    property var popupIds: []
    property bool panelOpen: false   // no popups while the history is on screen
    property alias dnd: saved.dnd

    readonly property int historyLimit: 50
    readonly property var times: JSON.parse(saved.times)   // id -> "HH:mm"

    function time(n) { return times[n.id] ?? ""; }

    function hidePopup(n) {
        popupIds = popupIds.filter(id => id !== n.id);
        if (n.transient) n.expire();   // asked not to be kept
    }

    // Click on a notification: do what the app wants, then drop it.
    function activate(n) {
        const action = n.actions.find(a => a.identifier === "default");
        if (action) action.invoke();
        if (n && n.tracked) n.dismiss();
    }

    function clear() { for (const n of [...all]) n.dismiss(); }

    onPanelOpenChanged: if (panelOpen) for (const n of [...popups]) hidePopup(n)

    // Survives hot reloads.
    PersistentProperties {
        id: saved
        reloadableId: "notifs"
        property bool dnd: false
        property string times: "{}"   // JSON: JS objects can't be carried over a reload
    }

    NotificationServer {
        id: server
        keepOnReload: true
        bodyMarkupSupported: true
        actionsSupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: (n) => {
            n.tracked = true;
            if (n.lastGeneration) return;   // carried over a reload, already seen

            const kept = {};
            for (const o of root.all) kept[o.id] = root.times[o.id];
            kept[n.id] = Qt.formatDateTime(new Date(), "HH:mm");
            saved.times = JSON.stringify(kept);

            const urgent = n.urgency === NotificationUrgency.Critical;
            if (!root.panelOpen && (!root.dnd || urgent)) root.popupIds = [...root.popupIds.filter(id => id !== n.id), n.id];
            else if (n.transient) n.expire();

            for (const old of root.all.slice(root.historyLimit)) old.dismiss();
        }
    }
}
