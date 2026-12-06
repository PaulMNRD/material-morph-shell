pragma Singleton

import QtQuick
import Quickshell

// SVG path data (24 × 24 grid, stroked) of the icons drawn in the design.
// Rendered by components/Icon.qml.
Singleton {
    readonly property string wifi: "M5 12.5a10 10 0 0 1 14 0M8.5 16a5 5 0 0 1 7 0M2 9a15 15 0 0 1 20 0M12 19.5h.01"
    readonly property string bluetooth: "M7 7l10 10-5 5V2l5 5L7 17"
    readonly property string bellOff: "M13.7 21a2 2 0 0 1-3.4 0M18.6 13A17 17 0 0 1 18 8M6.3 6.3A6 6 0 0 0 6 8c0 7-3 9-3 9h14M18 8a6 6 0 0 0-9.3-5M2 2l20 20"
    readonly property string moon: "M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8z"
    readonly property string volume: "M11 5L6 9H3v6h3l5 4zM15.5 8.5a5 5 0 0 1 0 7M19 5a10 10 0 0 1 0 14"
    // Not drawn in the design: volume with a cross, for the muted OSD
    // (see docs/decisions.md).
    readonly property string volumeMuted: "M11 5L6 9H3v6h3l5 4zM22 9l-6 6M16 9l6 6"
    readonly property string sun: "M12 8a4 4 0 1 0 0 8a4 4 0 1 0 0-8M12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"
    readonly property string sliders: "M4 21v-7M4 10V3M12 21v-9M12 8V3M20 21v-5M20 12V3M1 14h6M9 8h6M17 16h6"
    readonly property string lock: "M5 11h14v10H5zM8 11V7a4 4 0 0 1 8 0v4"
    readonly property string power: "M12 2v10M18.4 6.6a9 9 0 1 1-12.8 0"
    readonly property string prev: "M19 20L9 12l10-8zM5 19V5"
    readonly property string next: "M5 4l10 8-10 8zM19 5v14"
    readonly property string pause: "M8 5v14M16 5v14"
    readonly property string bolt: "M13 2L3 14h9l-1 8 10-12h-9z"
    readonly property string battery: "M3 8a2 2 0 0 1 2-2h12a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2zM22 11v2M7 10v4"
    readonly property string message: "M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"
    readonly property string search: "M11 4a7 7 0 1 0 0 14a7 7 0 1 0 0-14M21 21l-4.3-4.3"
    readonly property string chevronLeft: "M15 18l-6-6 6-6"
    readonly property string chevronRight: "M9 18l6-6-6-6"
    readonly property string play: "M5 4l14 8-14 8z"
}
