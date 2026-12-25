pragma Singleton

import Quickshell
import Quickshell.Services.Notifications
import QtQuick

Singleton {
    id: root

    property bool dnd: false
    property var popups: []
    readonly property alias tracked: server.trackedNotifications

    readonly property ScriptModel popupsModel: ScriptModel {
        values: root.popups
    }

    readonly property ScriptModel historyModel: ScriptModel {
        values: server.trackedNotifications.values.slice().reverse()
    }

    NotificationServer {
        id: server
        keepOnReload: false
        bodySupported: true
        bodyMarkupSupported: false
        actionsSupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: (notification) => {
            notification.tracked = true

            notification.closed.connect(() => {
                root.hidePopup(notification)
            })

            if (!root.dnd) {
                const next = [notification].concat(root.popups.filter(n => n !== notification))
                root.popups = next.slice(0, 5)
            }
        }
    }

    function resolveIcon(notification) {
        if (!notification)
            return ""
        const candidates = [notification.image ?? "", notification.appIcon ?? ""]
        for (let i = 0; i < candidates.length; i++) {
            const c = candidates[i]
            if (c.length === 0)
                continue
            if (c.indexOf("://") !== -1)
                return c
            if (c.startsWith("/"))
                return "file://" + c
            const resolved = Quickshell.iconPath(c, true)
            if (resolved.length > 0)
                return resolved
        }
        return ""
    }

    function hidePopup(notification) {
        const filtered = root.popups.filter(n => n !== notification)
        if (filtered.length !== root.popups.length)
            root.popups = filtered
    }

    function dismiss(notification) {
        hidePopup(notification)
        if (notification)
            notification.dismiss()
    }

    function clearAll() {
        root.popups = []
        const list = server.trackedNotifications.values.slice()
        for (let i = 0; i < list.length; i++) {
            list[i].dismiss()
        }
    }
}
