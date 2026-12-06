pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core
import qs.components
import qs.services

// One island per screen: a layer-shell surface hanging from the top edge.
//
// The island shows the current provider's form and morphs to its size and
// radius (Tokens.motion.grow / shrink) while the content swaps. Only the
// visible island receives input (see `mask`); the rest of the surface is
// transparent and click-through.
//
// The surface spans the screen width, so the island is centred by this item
// and never moves when the surface is resized. The surface height is raised
// before a grow and lowered only after a shrink, so it never resizes during
// a morph.
PanelWindow {
    id: root

    required property ShellScreen modelData

    // Transient events on this monitor? (island.transientsOnFocusedOnly)
    readonly property bool showsTransients: Config.island.monitors !== "all" || !Config.island.transientsOnFocusedOnly || modelData.name === Compositor.focusedScreenName
    readonly property IslandProvider provider: showsTransients ? IslandState.current : IslandState.currentPersistent

    property bool hovered: false
    property bool expanded: false
    readonly property Component targetComponent: {
        if (!provider)
            return null;
        if (expanded && provider.expandedComponent)
            return provider.expandedComponent;
        return provider.compactComponent;
    }

    // Two slots: the incoming form, and the outgoing one while it fades.
    property int activeSlot: 0
    readonly property FormSlot incoming: activeSlot === 0 ? slotA : slotB
    readonly property FormSlot outgoing: activeSlot === 0 ? slotB : slotA
    readonly property IslandForm form: incoming.form

    // The island morphs towards the incoming form's size and radius.
    readonly property real targetWidth: form?.implicitWidth ?? 0
    readonly property real targetHeight: form?.implicitHeight ?? 0
    readonly property real targetRadius: form?.islandRadius ?? 0
    property real surfaceHeight: 0

    screen: modelData

    anchors.top: true
    anchors.left: true
    anchors.right: true
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: Theme.ready

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "material-morph-shell"
    // Keyboard only while a form asks for it (notification reply).
    WlrLayershell.keyboardFocus: (form?.wantsKeyboard ?? false) ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    implicitHeight: Tokens.island.topMargin + Math.max(surfaceHeight, 1) + Tokens.island.outlineWidth

    mask: Region {
        item: island
        radius: island.radius

        Region {
            item: bubble.visible ? bubble : null
            radius: bubble.radius
        }
    }

    // Split bubble (screen recording): slides out from behind the island's
    // right end; the island and bubble stay centred as a pair.
    readonly property SplitProvider split: IslandState.split
    property real splitProgress: split ? 1 : 0
    readonly property real splitExtent: splitProgress * (Tokens.split.gap + bubble.width)

    Behavior on splitProgress {
        NumberAnimation {
            duration: root.split ? Tokens.motion.grow.duration : Tokens.motion.shrink.duration
            easing.type: Easing.BezierSpline
            easing.bezierCurve: root.split ? Tokens.motion.grow.curve : Tokens.motion.shrink.curve
        }
    }

    onProviderChanged: expanded = false
    onTargetComponentChanged: swapTo(targetComponent)
    // Width, height and radius often change together: morph once.
    onTargetWidthChanged: Qt.callLater(morph)
    onTargetHeightChanged: Qt.callLater(morph)
    onTargetRadiusChanged: Qt.callLater(morph)

    function swapTo(next: Component): void {
        if (root.incoming.component === next)
            return;
        if (!root.incoming.component) {
            // First form: no animation.
            root.incoming.enter(next, false);
            return;
        }
        root.activeSlot = 1 - root.activeSlot;
        root.outgoing.exit();
        root.incoming.enter(next, true);
    }

    function morph(): void {
        if (root.targetWidth <= 0 || root.targetHeight <= 0)
            return;
        if (island.width <= 0) {
            // First form: take its size at once.
            island.width = root.targetWidth;
            island.height = root.targetHeight;
            island.radius = root.targetRadius;
            root.surfaceHeight = root.targetHeight;
            return;
        }
        // "Shrink" when the island loses area (e.g. back to Idle), "grow"
        // otherwise. A running morph is retargeted from where it is.
        const shrinking = root.targetWidth * root.targetHeight < island.width * island.height;
        const motion = shrinking ? Tokens.motion.shrink : Tokens.motion.grow;
        morphAnimation.stop();
        for (const animation of [widthAnimation, heightAnimation, radiusAnimation]) {
            animation.duration = motion.duration;
            animation.easing.bezierCurve = motion.curve;
        }
        widthAnimation.to = root.targetWidth;
        heightAnimation.to = root.targetHeight;
        radiusAnimation.to = root.targetRadius;
        root.surfaceHeight = Math.max(root.surfaceHeight, root.targetHeight);
        morphAnimation.start();
    }

    ParallelAnimation {
        id: morphAnimation

        onFinished: root.surfaceHeight = island.height

        NumberAnimation {
            id: widthAnimation

            target: island
            property: "width"
            easing.type: Easing.BezierSpline
        }

        NumberAnimation {
            id: heightAnimation

            target: island
            property: "height"
            easing.type: Easing.BezierSpline
        }

        NumberAnimation {
            id: radiusAnimation

            target: island
            property: "radius"
            easing.type: Easing.BezierSpline
        }
    }

    // Expand after resting on the island (island.expandOnHoverDelayMs).
    Timer {
        interval: Config.island.expandOnHoverDelayMs
        running: root.hovered && !root.expanded && (root.provider?.expandedComponent ?? null) !== null
        onTriggered: root.expanded = true
    }

    // The split bubble and its ring, behind the island.
    Rectangle {
        anchors.fill: bubble
        anchors.margins: -Tokens.island.outlineWidth
        radius: bubble.radius + Tokens.island.outlineWidth
        visible: bubble.visible
        color: Theme.m3surfaceContainerHigh
    }

    Rectangle {
        id: bubble

        // The content of the last split shown, kept while it slides back in.
        property Component content: null

        x: island.x + island.width - width + root.splitProgress * (Tokens.split.gap + width)
        y: Tokens.island.topMargin
        width: (bubbleLoader.item as Item)?.implicitWidth ?? Tokens.split.width
        height: (bubbleLoader.item as Item)?.implicitHeight ?? Tokens.split.height
        radius: Tokens.radius.full(height)
        visible: root.splitProgress > 0
        color: Theme.m3surface

        Loader {
            id: bubbleLoader

            anchors.fill: parent
            sourceComponent: root.split?.component ?? bubble.content
            onLoaded: bubble.content = sourceComponent
        }

        StateLayer {
            contentColor: Theme.m3onSurface
            onClicked: root.split?.clicked()
        }
    }

    // Outer 1 px ring, drawn outside the island like the artboard's
    // `box-shadow: 0 0 0 1px`.
    Rectangle {
        anchors.fill: island
        anchors.margins: -Tokens.island.outlineWidth
        radius: island.radius + Tokens.island.outlineWidth
        color: Theme.m3surfaceContainerHigh
        opacity: (root.form?.outlined ?? true) ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: Tokens.motion.swapIn.duration
            }
        }
    }

    Rectangle {
        id: island

        // Grows down and outward from its centre.
        x: Math.round((root.width - width - root.splitExtent) / 2)
        y: Tokens.island.topMargin
        color: root.form?.islandColor ?? Theme.m3surface
        clip: true

        Behavior on color {
            ColorAnimation {
                duration: Tokens.motion.grow.duration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Tokens.motion.grow.curve
            }
        }

        FormSlot {
            id: slotA

            anchors.centerIn: parent
            screen: root.screen
        }

        FormSlot {
            id: slotB

            anchors.centerIn: parent
            screen: root.screen
        }

        HoverHandler {
            onHoveredChanged: {
                root.hovered = hovered;
                IslandState.hovered = hovered;
                if (!hovered)
                    root.expanded = false;
            }
        }

        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: event => root.provider?.scrolled(event.angleDelta.y / 120)
        }
    }
}
