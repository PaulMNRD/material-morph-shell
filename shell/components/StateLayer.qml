import QtQuick
import qs.core

// Material 3 state layer: the content colour laid over its parent at the
// hover / pressed opacity, plus the pointer handling. Fill the parent with
// it and connect `clicked`.
Rectangle {
    id: root

    // Usually the colour of the text or icon on the element.
    property color contentColor: Theme.m3onSurface
    readonly property bool hovered: hover.hovered
    readonly property bool pressed: tap.pressed

    signal clicked

    anchors.fill: parent
    radius: (parent as Rectangle)?.radius ?? 0
    color: contentColor
    opacity: tap.pressed ? Tokens.state.pressed : hover.hovered ? Tokens.state.hover : 0

    Behavior on opacity {
        NumberAnimation {
            duration: Tokens.state.duration
        }
    }

    HoverHandler {
        id: hover

        cursorShape: Qt.PointingHandCursor
    }

    TapHandler {
        id: tap

        onTapped: root.clicked()
    }
}
