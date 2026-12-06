pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Backlight brightness through `brightnessctl` (class "backlight" only, so
// keyboard LEDs are never picked). Changes made elsewhere (brightness keys
// bound to brightnessctl, light, the firmware…) are noticed through
// `udevadm monitor`, which reports every backlight change. Without a
// backlight or brightnessctl the service is unavailable; without udevadm only
// changes made through this service show.
Singleton {
    id: root

    property bool available: false
    // 0–1.
    property real value: 0

    signal changed

    // Fire `changed` after the next successful read.
    property bool notifyNext: false

    function refresh(notify: bool): void {
        root.notifyNext = root.notifyNext || notify;
        if (!info.running)
            info.running = true;
    }

    function set(target: real): void {
        if (!root.available)
            return;
        const percent = Math.round(Math.max(0, Math.min(1, target)) * 100);
        setter.command = ["brightnessctl", "--class=backlight", "--quiet", "set", `${percent}%`];
        setter.running = true;
    }

    // `brightnessctl -m info` prints "device,class,current,percent%,max".
    Process {
        id: info

        property bool didStart: false

        command: ["brightnessctl", "--machine-readable", "--class=backlight", "info"]
        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                const fields = text.trim().split("\n")[0]?.split(",") ?? [];
                const current = Number(fields[2]);
                const max = Number(fields[4]);
                if (fields.length < 5 || !(max > 0))
                    return;
                const value = current / max;
                const differs = value !== root.value;
                root.value = value;
                root.available = true;
                if (root.notifyNext && differs)
                    root.changed();
                root.notifyNext = false;
            }
        }

        onStarted: didStart = true
        onRunningChanged: {
            if (!running && !didStart)
                console.warn("[brightness] brightnessctl not found; the brightness OSD is disabled");
        }
        onExited: code => {
            if (code !== 0 && !root.available)
                console.warn("[brightness] no backlight device; the brightness OSD is disabled");
        }
    }

    Process {
        id: setter

        onExited: root.refresh(true)
    }

    Process {
        id: udev

        property bool didStart: false

        command: ["udevadm", "monitor", "--udev", "--subsystem-match=backlight"]
        running: root.available

        stdout: SplitParser {
            onRead: line => {
                if (line.includes(" change "))
                    root.refresh(true);
            }
        }

        onStarted: didStart = true
        onRunningChanged: {
            if (!running && !didStart)
                console.warn("[brightness] udevadm not found; brightness changes made outside the shell won't show");
        }
    }
}
