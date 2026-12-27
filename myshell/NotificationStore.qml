pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

// The one notification server, shared by the toasts and the menu
Singleton {
    id: root

    property var toasts: []      // currently popping up
    readonly property var history: [...server.trackedNotifications.values].reverse()  // newest first

    function hideToast(n) {      // hide the popup, keep it in history
        toasts = toasts.filter(t => t !== n)
    }

    function clearAll() {
        const all = [...server.trackedNotifications.values]
        all.forEach(n => n.dismiss())
    }

    NotificationServer {
        id: server
        onNotification: n => {
            n.tracked = true
            n.closed.connect(() => root.hideToast(n))
            root.toasts = [n, ...root.toasts.filter(t => t !== n)]
        }
    }
}