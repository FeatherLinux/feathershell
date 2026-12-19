pragma Singleton
import QtQuick
import org.feathershell
import Quickshell
import Quickshell.Services.Notifications

// Notification daemon. Every notification is kept in `history` until it is
// dismissed. Ones that arrive while DND is off are also shown as popups.
Singleton {
    id: root

    // Do Not Disturb lives in the shared settings file.
    readonly property bool dnd: FeatherSettings.doNotDisturb
    function setDnd(on) { FeatherSettings.doNotDisturb = on; }
    property var popups: []

    readonly property var history: server.trackedNotifications.values

    function removePopup(n) {
        popups = popups.filter(p => p !== n);
    }

    function clearAll() {
        for (const n of server.trackedNotifications.values.slice())
            n.dismiss();
        popups = [];
    }

    NotificationServer {
        id: server

        keepOnReload: true
        actionsSupported: true
        bodySupported: true
        bodyMarkupSupported: false
        imageSupported: true
        persistenceSupported: true

        onNotification: n => {
            n.tracked = true;
            n.closed.connect(() => root.removePopup(n));
            if (!root.dnd || n.urgency === NotificationUrgency.Critical)
                root.popups = [...root.popups, n];
        }
    }
}
