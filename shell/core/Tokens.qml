pragma Singleton

import QtQuick
import Quickshell

// Shape, size and spacing tokens from the "Island states" and "Theme tokens"
// artboards. Components read these by name and never hold raw values.
Singleton {
    component IslandTokens: QtObject {
        // "It hangs 10 px below the top edge" (Island states).
        readonly property int topMargin: 10
        // 1 px ring around compact forms (box-shadow 0 0 0 1px surfaceContainerHigh).
        readonly property int outlineWidth: 1
    }

    component SizeTokens: QtObject {
        readonly property int idleWidth: 340
        readonly property int idleHeight: 40
    }

    component RadiusTokens: QtObject {
        readonly property int islandExpanded: 36
        readonly property int card: 28
        readonly property int tile: 20
        readonly property int primaryAction: 16
        readonly property int chip: 8

        // "Full" shape: half the height of the item it is applied to.
        function full(height: real): real {
            return height / 2;
        }
    }

    readonly property IslandTokens island: IslandTokens {}
    readonly property SizeTokens size: SizeTokens {}
    readonly property RadiusTokens radius: RadiusTokens {}
}
