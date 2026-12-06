pragma ComponentBehavior: Bound
pragma Singleton

import QtQuick
import Quickshell
import qs.core
import Quickshell.Io
import Quickshell.Services.Notifications

// The notification daemon. Only one program can own
// org.freedesktop.Notifications: with mako, dunst or swaync running, the
// island can't receive notifications, says so once, and the module disables
// itself.
Singleton {
    id: root

    readonly property bool enabled: Config.modules.notifications.enabled
    // false when another daemon owns the bus name.
    property bool available: true
    // Do not disturb: only critical notifications show. Starts from config;
    // toggled by the dashboard and IPC.
    property bool doNotDisturb: Config.modules.notifications.doNotDisturb

    signal received(Notification notification)

    LazyLoader {
        active: root.enabled

        NotificationServer {
            keepOnReload: true
            bodySupported: true
            bodyMarkupSupported: false
            actionsSupported: true
            imageSupported: true
            inlineReplySupported: true

            onNotification: notification => {
                if (root.doNotDisturb && notification.urgency !== NotificationUrgency.Critical)
                    return;
                notification.tracked = true;
                root.received(notification);
            }

            Component.onCompleted: ownerCheck.start()
        }
    }

    // Give the server a moment to claim the name, then see who has it.
    Timer {
        id: ownerCheck

        interval: 1000
        onTriggered: busctl.running = true
    }

    // While another daemon has the name, Quickshell retries when it goes
    // away; notice that.
    Timer {
        interval: 10000
        repeat: true
        running: root.enabled && !root.available
        onTriggered: busctl.running = true
    }

    Process {
        id: busctl

        command: ["busctl", "--user", "--no-pager", "status", "org.freedesktop.Notifications"]

        stdout: StdioCollector {
            onStreamFinished: {
                const pid = Number(text.match(/^PID=(\d+)$/m)?.[1] ?? 0);
                const comm = text.match(/^Comm=(.*)$/m)?.[1] ?? "another program";
                const ours = pid === 0 || pid === Quickshell.processId;
                if (!ours && root.available)
                    console.warn(`[notifications] ${comm} (pid ${pid}) is the notification daemon; stop it to get notifications in the island. Notifications are disabled.`);
                else if (ours && !root.available)
                    console.info("[notifications] the island is now the notification daemon");
                root.available = ours;
            }
        }
    }
}
