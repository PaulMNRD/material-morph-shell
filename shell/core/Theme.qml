pragma Singleton

import QtQuick
import Quickshell

// Colour roles from the "Theme tokens" artboard (Catppuccin Mocha × Material 3).
// M0: hardcoded reference theme. M1 loads themes from JSON files.
Singleton {
    readonly property color m3primary: "#cba6f7"
    readonly property color m3onPrimary: "#11111b"
    readonly property color m3primaryContainer: "#403956"
    readonly property color m3secondary: "#b4befe"
    readonly property color m3tertiary: "#fab387"
    readonly property color m3surface: "#11111b"
    readonly property color m3surfaceContainerLow: "#181825"
    readonly property color m3surfaceContainer: "#1e1e2e"
    readonly property color m3surfaceContainerHigh: "#313244"
    readonly property color m3surfaceContainerHighest: "#45475a"
    readonly property color m3outline: "#585b70"
    readonly property color m3onSurface: "#cdd6f4"
    readonly property color m3onSurfaceVariant: "#a6adc8"
    readonly property color m3error: "#f38ba8"
    readonly property color m3success: "#a6e3a1"
    readonly property color m3brightness: "#f9e2af"
}
