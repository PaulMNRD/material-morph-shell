pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

// Default output volume through PipeWire. `changed` fires when the volume or
// mute state of the default sink changes (from keys, pavucontrol, scrolling…),
// but not when the default sink itself is swapped or first bound.
Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property bool available: sink !== null
    // 0–1 (may exceed 1 when boosted).
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false

    signal changed

    // Last seen state, to tell real changes from initial binding.
    property PwNode seenSink: null
    property real seenVolume: 0
    property bool seenMuted: false

    function setVolume(value: real): void {
        if (!root.sink?.ready)
            return;
        root.sink.audio.volume = Math.max(0, Math.min(1, value));
        if (value > 0)
            root.sink.audio.muted = false;
    }

    function check(): void {
        if (!root.sink?.ready)
            return;
        const known = root.seenSink === root.sink;
        const differs = root.seenVolume !== root.volume || root.seenMuted !== root.muted;
        root.seenSink = root.sink;
        root.seenVolume = root.volume;
        root.seenMuted = root.muted;
        if (known && differs)
            root.changed();
    }

    onVolumeChanged: check()
    onMutedChanged: check()

    Connections {
        target: root.sink

        function onReadyChanged(): void {
            root.check();
        }
    }

    PwObjectTracker {
        objects: [root.sink]
    }

    Timer {
        // PipeWire comes up asynchronously; warn once if there is no sink.
        interval: 3000
        running: true
        onTriggered: {
            if (!root.available)
                console.warn("[audio] no PipeWire output; the volume OSD is disabled");
        }
    }
}
