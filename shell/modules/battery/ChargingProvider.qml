pragma ComponentBehavior: Bound

import QtQuick
import qs.core
import qs.services

// Charging: shown for modules.battery.chargingTimeoutMs when a charger is
// plugged in.
IslandProvider {
    id: root

    providerId: "charging"
    kind: IslandProvider.Kind.Transient
    enabled: Config.modules.battery.enabled && Battery.available
    priority: Config.modules.battery.chargingPriority
    timeout: Config.modules.battery.chargingTimeoutMs

    compactComponent: Component {
        Charging {}
    }

    readonly property Connections plug: Connections {
        target: Battery

        function onPluggedIn(): void {
            root.trigger();
        }
    }
}
