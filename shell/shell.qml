// Qt's default animation driver steps by an estimated vsync interval and ran
// the morph ~10% fast on a 180 Hz monitor; the wall-clock driver keeps the
// design's durations exact (see docs/decisions.md).
//@ pragma DefaultEnv QSG_USE_SIMPLE_ANIMATION_DRIVER=1
import QtQuick
import Quickshell
import qs.core
import qs.services
import qs.island
import qs.modules.idle as IdleModule
import qs.modules.osd as OsdModule
import qs.modules.media as MediaModule
import qs.modules.notifications as NotificationsModule
import qs.modules.battery as BatteryModule
import qs.modules.recording as RecordingModule

ShellRoot {
    id: root

    // Monitors that get an island (config island.monitors).
    function showsOn(screen: ShellScreen): bool {
        const monitors = Config.island.monitors;
        if (monitors === "all")
            return true;
        if (monitors === "focused")
            return screen.name === Compositor.focusedScreenName;
        return monitors.includes(screen.name);
    }

    // Providers, one instance each; they register with IslandState.
    IdleModule.Provider {}
    OsdModule.Provider {}
    MediaModule.Provider {}
    NotificationsModule.Provider {}
    BatteryModule.ChargingProvider {}
    BatteryModule.LowBatteryProvider {}
    // Split bubble.
    RecordingModule.Provider {}

    Variants {
        model: Array.prototype.filter.call(Quickshell.screens, screen => root.showsOn(screen))

        Island {}
    }
}
