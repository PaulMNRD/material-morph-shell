pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.UPower

// Laptop battery through UPower. On machines without one (or without the
// UPower daemon) `available` is false and nothing battery-related shows.
Singleton {
    id: root

    readonly property UPowerDevice device: UPower.displayDevice
    readonly property bool available: device?.ready === true && device.isLaptopBattery
    // 0–100.
    readonly property int percentage: available ? Math.round(device.percentage * 100) : 0
    readonly property bool charging: available && device.state === UPowerDeviceState.Charging
}
