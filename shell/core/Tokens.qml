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
        // Media · hover title, calendar month: 17 / 600.
        readonly property TypeStyle titleSmall: TypeStyle {
            baseSize: 17
            weight: Font.DemiBold
        }
        // Notification buttons: 13 / 600.
        readonly property TypeStyle button: TypeStyle {
            baseSize: 13
            weight: Font.DemiBold
        }
        // "Power saver" button: 12 / 600.
        readonly property TypeStyle buttonSmall: TypeStyle {
            baseSize: 12
            weight: Font.DemiBold
        }
        // Notification app line, media times: 12 / 400.
        readonly property TypeStyle caption: TypeStyle {
            baseSize: 12
            weight: Font.Normal
        }
        // OSD value, Charging and Low battery text: 14 / 600.
        readonly property TypeStyle labelMedium: TypeStyle {
            baseSize: 14
            weight: Font.DemiBold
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
        readonly property int medium: 20
        // Media buttons, Charging and Low battery icons.
        readonly property int compact: 18
        readonly property real strokeThin: 1.5
        readonly property real strokeHeavy: 3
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

    // One morph phase ("Motion · the morph"). `duration` already applies
    // config.animations (speed multiplier, or 0 when disabled).
    component Motion: QtObject {
        required property int baseDuration
        // Cubic bezier control points, as Easing.BezierSpline wants them.
        required property list<real> curve
        readonly property int duration: root.scaled(baseDuration)
    }

    component MotionTokens: QtObject {
        // Width, height, radius · emphasized.
        readonly property Motion grow: Motion {
            baseDuration: 450
            curve: [0.2, 0, 0, 1, 1, 1]
        }
        // Back to a smaller form · emphasized accelerate.
        readonly property Motion shrink: Motion {
            baseDuration: 350
            curve: [0.3, 0, 0.8, 0.15, 1, 1]
        }
        // Content swap: the old form fades out over 100 ms; the new one fades
        // and scales in from 0.92 over 200 ms, starting 150 ms in.
        readonly property Motion swapOut: Motion {
            baseDuration: 100
            curve: [0.05, 0.7, 0.1, 1, 1, 1]
        }
        readonly property Motion swapIn: Motion {
            baseDuration: 200
            curve: [0.05, 0.7, 0.1, 1, 1, 1]
        }
        readonly property int swapInDelay: root.scaled(150)
        readonly property real swapInScale: 0.92
    }

    // Volume / Brightness OSD (Island states).
    component OsdTokens: QtObject {
        readonly property int width: 320
        readonly property int height: 48
        readonly property int paddingX: 16
        readonly property int spacing: 12
        readonly property int valueWidth: 26
    }

    // The split slider: filled bar · handle · track (Dashboard and OSD).
    component SliderStyle: QtObject {
        required property int barHeight
        required property int handleHeight
        required property int handleWidth
        required property int gap
        // Radius of the bar's outer ends, and of the ends next to the handle.
        required property int outerRadius
        required property int innerRadius
    }

    component SliderTokens: QtObject {
        readonly property SliderStyle osd: SliderStyle {
            barHeight: 12
            handleHeight: 28
            handleWidth: 4
            gap: 4
            outerRadius: 6
            innerRadius: 3
        }
        readonly property SliderStyle dashboard: SliderStyle {
            barHeight: 20
            handleHeight: 44
            handleWidth: 4
            gap: 6
            outerRadius: 10
            innerRadius: 4
        }
    }

    // MD3 state layers: content colour over the element at these opacities.
    component StateTokens: QtObject {
        readonly property real hover: 0.08
        readonly property real pressed: 0.10
        readonly property real focus: 0.10
        // Disabled content opacity.
        readonly property real disabled: 0.38
        readonly property int duration: root.scaled(150)
    }

    // Album-art placeholder ("Media"): a tertiary square, a primary disc
    // overflowing its top right and, from 40 px up, a surface disc. Sizes and
    // offsets as fractions of the art size, measured on the 64 px artboard.
    component ArtTokens: QtObject {
        readonly property real discSize: 1.094
        readonly property real discX: 0.3125
        readonly property real discY: -0.344
        readonly property real holeSize: 0.5
        readonly property real holeX: 0.125
        readonly property real holeY: 0.406
        readonly property int holeMinSize: 40
    }

    component MediaTokens: QtObject {
        // Media · compact, 380 × 40.
        readonly property int compactWidth: 380
        readonly property int compactHeight: 40
        readonly property int compactPaddingLeft: 8
        readonly property int compactPaddingRight: 14
        readonly property int compactSpacing: 10
        readonly property int compactArt: 26
        // Level bars: resting heights 10 / 18 / 7 / 14 of 18.
        readonly property int barWidth: 3
        readonly property int barSpacing: 3
        readonly property int barMaxHeight: 18
        readonly property int barMinHeight: 3
        readonly property list<real> barWeights: [0.556, 1, 0.389, 0.778]
        readonly property int barRadius: 2
        // Bars ease towards the level over this time.
        readonly property int barSmoothing: root.scaled(80)
        // level = min(1, sqrt(peak) × gain): quiet passages still move.
        readonly property real levelGain: 1.2
        // The artist part keeps at least this share of the text width.
        readonly property real artistMinShare: 0.4
        // Media · hover, 440 × 176.
        readonly property int expandedWidth: 440
        readonly property int expandedHeight: 176
        readonly property int expandedPadding: 18
        readonly property int expandedSpacing: 12
        readonly property int headerSpacing: 14
        readonly property int textSpacing: 2
        readonly property int expandedArt: 64
        readonly property int artRadius: 16
        readonly property int controlSpacing: 2
        readonly property int skipSize: 40
        readonly property int playWidth: 52
        readonly property int playHeight: 44
        // Progress row: times · wavy bar.
        readonly property int progressSpacing: 10
        readonly property int progressHeight: 12
        readonly property real progressStroke: 4
        // The played part is a wave: 12 px per period, 2 px above and below.
        readonly property real waveLength: 12
        readonly property real waveAmplitude: 2
        // Gap between the wave and the rest of the track.
        readonly property real progressGap: 8
    }

    component NotificationTokens: QtObject {
        // 440 × 132 with buttons; 88 without (132 − buttons − spacing).
        readonly property int width: 440
        readonly property int height: 132
        readonly property int heightNoActions: 88
        readonly property int paddingX: 18
        readonly property int paddingY: 16
        readonly property int spacing: 12
        readonly property int iconSize: 40
        readonly property int textSpacing: 2
        readonly property int buttonHeight: 32
        readonly property int buttonPaddingX: 16
        readonly property int buttonSpacing: 8
        readonly property int maxButtons: 3
    }

    component ChargingTokens: QtObject {
        readonly property int width: 300
        readonly property int height: 40
        readonly property int paddingX: 16
        readonly property int spacing: 10
        readonly property int barWidth: 64
        readonly property int barHeight: 10
    }

    component LowBatteryTokens: QtObject {
        readonly property int width: 360
        readonly property int height: 40
        readonly property int paddingLeft: 16
        readonly property int paddingRight: 6
        readonly property int spacing: 10
        readonly property int buttonHeight: 28
        readonly property int buttonPaddingX: 12
    }

    // Split bubble (screen recording): 96 × 40, 8 px right of the island.
    component SplitTokens: QtObject {
        readonly property int width: 96
        readonly property int height: 40
        readonly property int gap: 8
        readonly property int dotSize: 10
        readonly property int spacing: 8
    }

    // `ms` scaled by config.animations.speed; 0 when animations are disabled.
    function scaled(ms: int): int {
        return Config.animations.enabled ? Math.round(ms * Config.animations.speed) : 0;
    }

    readonly property string fontFamily: Config.font.family
    readonly property real fontScale: Config.font.scale

    readonly property IslandTokens island: IslandTokens {}
    readonly property SizeTokens size: SizeTokens {}
    readonly property RadiusTokens radius: RadiusTokens {}
    readonly property TypeTokens type: TypeTokens {}
    readonly property IconTokens icon: IconTokens {}
    readonly property IdleTokens idle: IdleTokens {}
    readonly property MotionTokens motion: MotionTokens {}
    readonly property OsdTokens osd: OsdTokens {}
    readonly property SliderTokens slider: SliderTokens {}
    readonly property StateTokens state: StateTokens {}
    readonly property ArtTokens art: ArtTokens {}
    readonly property MediaTokens media: MediaTokens {}
    readonly property NotificationTokens notification: NotificationTokens {}
    readonly property ChargingTokens charging: ChargingTokens {}
    readonly property LowBatteryTokens lowBattery: LowBatteryTokens {}
    readonly property SplitTokens split: SplitTokens {}
}
