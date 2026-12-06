pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Network state from NetworkManager, through `nmcli`. `nmcli monitor` streams
// a line on every change; each one triggers a fresh query. Without nmcli or
// NetworkManager the service reports itself unavailable, with one warning.
Singleton {
    id: root

    property bool available: true
    property bool wifiConnected: false

    function refresh(): void {
        if (root.available && !query.running)
            query.running = true;
    }

    function disable(reason: string): void {
        if (!root.available)
            return;
        root.available = false;
        root.wifiConnected = false;
        console.warn(`[network] ${reason}; network status is disabled`);
    }

    Process {
        id: query

        // A process that fails to start (binary missing) never emits
        // `started` nor `exited`; it only stops running.
        property bool didStart: false

        command: ["nmcli", "-t", "-f", "TYPE,STATE", "device"]
        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                root.wifiConnected = text.split("\n").some(line => line === "wifi:connected");
            }
        }

        onStarted: didStart = true
        onRunningChanged: {
            if (!running && !didStart)
                root.disable("nmcli not found");
        }
        onExited: code => {
            if (code !== 0)
                root.disable(`nmcli exited with code ${code}`);
        }
    }

    Process {
        id: monitor

        command: ["nmcli", "monitor"]
        // Starts after the first query succeeds, so a missing nmcli is
        // reported once.
        running: root.available && query.didStart

        stdout: SplitParser {
            onRead: debounce.restart()
        }

        onExited: code => root.disable(`nmcli monitor stopped (code ${code})`)
    }

    // Changes come in bursts; query once the burst is over.
    Timer {
        id: debounce

        interval: 200
        onTriggered: root.refresh()
    }
}
