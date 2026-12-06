pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Services.Notifications
import qs.core
import qs.services

// Notification: shows the newest notification for modules.notifications
// .timeoutMs (paused while hovered). A newer one replaces it. Critical
// notifications, and a reply being typed, hold the island until handled.
IslandProvider {
    id: root

    property Notification notification: null
    property bool replying: false

    providerId: "notifications"
    kind: IslandProvider.Kind.Transient
    enabled: Notifications.enabled && Notifications.available
    priority: Config.modules.notifications.priority
    timeout: Config.modules.notifications.timeoutMs
    pinned: replying || notification?.urgency === NotificationUrgency.Critical

    compactComponent: Component {
        Compact {
            provider: root
        }
    }

    // Close the island on this notification. `expire` tells the app it timed
    // out rather than being dismissed by the user.
    function close(expire: bool): void {
        const n = root.notification;
        root.notification = null;
        root.replying = false;
        root.active = false;
        if (n)
            expire ? n.expire() : n.dismiss();
    }

    function invokeDefault(): void {
        const actions = root.notification ? Array.from(root.notification.actions) : [];
        const action = actions.find(a => a.identifier === "default");
        if (action)
            action.invoke();
        root.close(false);
    }

    function invoke(action: NotificationAction): void {
        action.invoke();
        root.close(false);
    }

    function reply(text: string): void {
        root.notification?.sendInlineReply(text);
        root.close(false);
    }

    onActiveChanged: {
        // Timed out.
        if (!active && notification)
            close(true);
    }

    readonly property Connections server: Connections {
        target: Notifications

        function onReceived(notification: Notification): void {
            const previous = root.notification;
            root.replying = false;
            root.notification = notification;
            if (previous && previous !== notification)
                previous.expire();
            root.trigger();
        }
    }

    readonly property Connections current: Connections {
        target: root.notification

        function onClosed(): void {
            // Closed by the app, or by us above.
            root.notification = null;
            root.replying = false;
            root.active = false;
        }
    }
}
