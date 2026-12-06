pragma ComponentBehavior: Bound

import QtQuick
import qs.core
import qs.services

// Volume and Brightness OSD: one transient provider with two modes, so
// switching between them never re-morphs the island.
IslandProvider {
    id: root

    // "volume" or "brightness".
    property string mode: "volume"
    // Change per wheel notch on the OSD.
    readonly property real scrollStep: 0.05

    providerId: "osd"
    kind: IslandProvider.Kind.Transient
    enabled: Config.modules.osd.enabled && (Audio.available || Brightness.available)
    priority: Config.modules.osd.priority
    timeout: Config.modules.osd.timeoutMs

    compactComponent: Component {
        Compact {
            mode: root.mode
        }
    }

    function show(newMode: string): void {
        root.mode = newMode;
        root.trigger();
    }

    onScrolled: steps => {
        if (root.mode === "volume")
            Audio.setVolume(Audio.volume + steps * root.scrollStep);
        else
            Brightness.set(Brightness.value + steps * root.scrollStep);
    }

    readonly property Connections audioEvents: Connections {
        target: Audio

        function onChanged(): void {
            root.show("volume");
        }
    }

    readonly property Connections brightnessEvents: Connections {
        target: Brightness

        function onChanged(): void {
            root.show("brightness");
        }
    }
}
