pragma ComponentBehavior: Bound
pragma Singleton

import QtQuick
import Quickshell
import qs.core
import Quickshell.Hyprland

// Screen capture in progress, from Hyprland's `screencastv2` events (any
// recorder or screen share using screencopy or the portal). A screenshot
// fires the same events for a fraction of a second, so a capture only counts
// once it has lasted `confirmMs`. Hyprland only; other
// compositors report the service unavailable.
Singleton {
    id: root

    readonly property bool available: Compositor.isHyprland
    readonly property int confirmMs: 1000

    // Captures in progress, by "<owner type>,<target>".
    property var captures: ({})
    readonly property bool capturing: Object.keys(captures).length > 0
    property bool active: false
    property real startedAt: 0
    // Seconds since the capture started, while active.
    property int elapsed: 0

    // "00:42", or "1:02:03" from one hour.
    readonly property string elapsedText: {
        const h = Math.floor(elapsed / 3600);
        const m = String(Math.floor(elapsed / 60) % 60).padStart(2, "0");
        const s = String(elapsed % 60).padStart(2, "0");
        return h > 0 ? `${h}:${m}:${s}` : `${m}:${s}`;
    }

    function stop(): void {
        const command = Config.modules.recording.stopCommand;
        if (command.length > 0)
            Quickshell.execDetached(command);
    }

    onCapturingChanged: {
        if (capturing) {
            root.startedAt = Date.now();
            confirm.restart();
        } else {
            confirm.stop();
            root.active = false;
        }
    }

    Connections {
        target: root.available ? Hyprland : null

        function onRawEvent(event: HyprlandEvent): void {
            if (event.name !== "screencastv2")
                return;
            const [state, ...target] = event.data.split(",");
            const key = target.join(",");
            const captures = Object.assign({}, root.captures);
            if (state === "1")
                captures[key] = true;
            else
                delete captures[key];
            root.captures = captures;
        }
    }

    Timer {
        id: confirm

        interval: root.confirmMs
        onTriggered: root.active = true
    }

    Timer {
        interval: 1000
        repeat: true
        triggeredOnStart: true
        running: root.active
        onTriggered: root.elapsed = Math.floor((Date.now() - root.startedAt) / 1000)
    }
}
