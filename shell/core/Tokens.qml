pragma ComponentBehavior: Bound
pragma Singleton

import QtQuick
import Quickshell

// Shape, type, size and spacing tokens from the "Island states" and "Theme
// tokens" artboards. Components read these by name and never hold raw values.
Singleton {
    id: root

    component IslandTokens: QtObject {
        // "It hangs 10 px below the top edge" (Island states).
        readonly property int topMargin: 10
        // 1 px ring around compact forms (box-shadow 0 0 0 1px surfaceContainerHigh).
        readonly property int outlineWidth: 1
    }

    component SizeTokens: QtObject {
        readonly property int idleHeight: 40
    }

    component RadiusTokens: QtObject {
        // Dashboard and Launcher: 36 on every corner.
        readonly property int islandExpanded: 36
        // Media · hover and Notification.
        readonly property int islandMedium: 32
        readonly property int card: 28
        readonly property int tile: 20
        readonly property int primaryAction: 16
        readonly property int chip: 8

        // "Full" shape: half the height of the item it is applied to.
        function full(height: real): real {
            return height / 2;
        }
    }

    // One text style of the type scale ("Type · Roboto Flex").
    component TypeStyle: QtObject {
        required property real baseSize
        required property int weight
        property real letterSpacing: 0
        property bool caps: false
        readonly property real size: baseSize * root.fontScale
    }

    component TypeTokens: QtObject {
        readonly property TypeStyle headline: TypeStyle {
            baseSize: 28
            weight: Font.Medium
        }
        readonly property TypeStyle title: TypeStyle {
            baseSize: 20
            weight: Font.DemiBold
        }
        // "Label · island text".
        readonly property TypeStyle label: TypeStyle {
            baseSize: 15
            weight: Font.DemiBold
        }
        // Idle status text (battery percentage): 13 / 500.
        readonly property TypeStyle labelSmall: TypeStyle {
            baseSize: 13
            weight: Font.Medium
        }
        // "Body · secondary lines".
        readonly property TypeStyle body: TypeStyle {
            baseSize: 14
            weight: Font.Normal
        }
        readonly property TypeStyle overline: TypeStyle {
            baseSize: 12
            weight: Font.DemiBold
            letterSpacing: 0.6
            caps: true
        }
    }

    component IconTokens: QtObject {
        // Icons are drawn on a 24 × 24 grid, like the design's SVGs.
        readonly property int grid: 24
        readonly property int small: 16
        readonly property real stroke: 2
        readonly property real strokeBold: 2.2
    }

    component IdleTokens: QtObject {
        readonly property int paddingX: 16
        readonly property int dotSize: 8
        readonly property int dotActiveWidth: 24
        readonly property int dotSpacing: 6
        // Gap between the Wi-Fi icon and the battery percentage.
        readonly property int statusSpacing: 8
        // Gap between the three groups (workspaces, clock, status). The artboard
        // spreads them with space-between over 340 px; with its content (5 dots,
        // "17:03", Wi-Fi + "78%" in Roboto Flex) that gap is
        // (340 - 2 × 16 - 80 - 38.5 - 50.5) / 2 = 69.5. A fixed gap lets the
        // island shrink when a group is hidden.
        readonly property real groupGap: 69.5
        // At least this many workspace dots are shown ("Workspace 2 of 5").
        readonly property int minWorkspaces: 5
    }

    readonly property string fontFamily: Config.font.family
    readonly property real fontScale: Config.font.scale

    readonly property IslandTokens island: IslandTokens {}
    readonly property SizeTokens size: SizeTokens {}
    readonly property RadiusTokens radius: RadiusTokens {}
    readonly property TypeTokens type: TypeTokens {}
    readonly property IconTokens icon: IconTokens {}
    readonly property IdleTokens idle: IdleTokens {}
}
