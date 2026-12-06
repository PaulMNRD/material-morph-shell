import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.core

// One island per screen: a layer-shell surface hanging from the top edge.
// It shows the current provider's form and takes that form's size. Only the
// visible island receives input (see `mask`); the rest of the surface is
// transparent and click-through.
PanelWindow {
    id: root

    required property ShellScreen modelData
    readonly property IslandForm form: content.item as IslandForm

    screen: modelData

    anchors.top: true
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: Theme.ready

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
        width: root.form?.implicitWidth ?? Tokens.size.idleWidth
        height: root.form?.implicitHeight ?? Tokens.size.idleHeight
        radius: root.form?.islandRadius ?? Tokens.radius.full(height)
        color: Theme.m3surface
        clip: true

        Loader {
            id: content

            anchors.fill: parent
            sourceComponent: IslandState.current?.compactComponent ?? null
        }

        Binding {
            target: root.form
            property: "screen"
            value: root.screen
            when: root.form !== null
        }
    }
}
