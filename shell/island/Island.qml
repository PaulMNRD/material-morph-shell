import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core

// One island per screen: a layer-shell surface hanging from the top edge.
// Only the visible island receives input (see `mask`); the rest of the
// surface is transparent and click-through.
PanelWindow {
    id: root

    required property ShellScreen modelData

    screen: modelData

    anchors.top: true
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "material-morph-shell"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    implicitWidth: island.width + 2 * Tokens.island.outlineWidth
    implicitHeight: Tokens.island.topMargin + island.height + Tokens.island.outlineWidth

    mask: Region {
        item: island
        radius: island.radius
    }

    // Outer 1 px ring, drawn outside the island like the artboard's
    // `box-shadow: 0 0 0 1px`.
    Rectangle {
        anchors.fill: island
        anchors.margins: -Tokens.island.outlineWidth
        radius: island.radius + Tokens.island.outlineWidth
        color: Theme.m3surfaceContainerHigh
    }

    Rectangle {
        id: island

        x: Tokens.island.outlineWidth
        y: Tokens.island.topMargin
        width: Tokens.size.idleWidth
        height: Tokens.size.idleHeight
        radius: Tokens.radius.full(island.height)
        color: Theme.m3surface
        clip: true
    }
}
