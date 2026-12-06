pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

// Laptop battery through UPower. On machines without one (or without the
// UPower daemon) `available` is false and nothing battery-related shows.
Singleton {
    id: root

    readonly property UPowerDevice device: UPower.displayDevice
    readonly property bool available: device?.ready === true && device.isLaptopBattery
    // 0–100.
    readonly property int percentage: available ? Math.round(device.percentage * 100) : 0
    readonly property bool charging: available && (device.state === UPowerDeviceState.Charging || device.state === UPowerDeviceState.PendingCharge)
    // Seconds until empty; 0 when unknown or charging.
    readonly property real timeToEmpty: available ? device.timeToEmpty : 0

    // Fires when a charger is plugged in (not at startup).
    signal pluggedIn

    property bool seenCharging: false
    property bool seen: false
    onChargingChanged: {
        if (root.seen && root.charging && !root.seenCharging)
            root.pluggedIn();
        root.seenCharging = root.charging;
    }
    onAvailableChanged: {
        root.seen = root.available;
        root.seenCharging = root.charging;
    }

    // Power profiles (power-profiles-daemon or tuned-ppd).
    property bool powerProfilesAvailable: false
    readonly property bool powerSaverActive: powerProfilesAvailable && PowerProfiles.profile === PowerProfile.PowerSaver

    function enablePowerSaver(): void {
        if (root.powerProfilesAvailable)
            PowerProfiles.profile = PowerProfile.PowerSaver;
    }

    // "about 25 min left", "about 1 h 40 min left", or "" when unknown.
    function timeLeftText(): string {
        const minutes = Math.round(root.timeToEmpty / 60);
        if (minutes <= 0)
            return "";
        if (minutes < 60)
            return `about ${minutes} min left`;
        return `about ${Math.floor(minutes / 60)} h ${minutes % 60} min left`;
    }

    // Only ask for power profiles where there is a battery, and only if the
    // daemon exists, so desktops don't get D-Bus activation warnings.
    Process {
        running: root.available
        command: ["busctl", "--system", "--no-pager", "status", "org.freedesktop.UPower.PowerProfiles"]
        onExited: code => root.powerProfilesAvailable = code === 0
    }
}
