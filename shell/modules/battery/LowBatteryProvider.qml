pragma ComponentBehavior: Bound

import QtQuick
import qs.core
import qs.services

// Low battery: at modules.battery.lowThreshold % or less while discharging.
// Stays until charging or dismissed (click the island); a dismissal lasts
// until the battery charges or rises above the threshold again.
IslandProvider {
    id: root

    readonly property bool low: Battery.available && !Battery.charging && Battery.percentage <= Config.modules.battery.lowThreshold
    property bool dismissed: false

    providerId: "lowBattery"
    kind: IslandProvider.Kind.Persistent
    enabled: Config.modules.battery.enabled && Battery.available
    priority: Config.modules.battery.lowPriority
    active: low && !dismissed

    onLowChanged: {
        if (!low)
            dismissed = false;
    }

    compactComponent: Component {
        LowBattery {
            onDismissed: root.dismissed = true
        }
    }
}
