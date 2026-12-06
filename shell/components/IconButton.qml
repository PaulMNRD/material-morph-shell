import QtQuick
import qs.core

// A button holding one icon: round by default, any size and radius (the
// media play button is 52 × 44 with radius 16).
Rectangle {
    id: root

    property string icon
    property int iconSize: Tokens.icon.compact
    property real strokeWidth: Tokens.icon.stroke
    property color contentColor: Theme.m3onSurface
    property string label

    signal clicked

    implicitWidth: implicitHeight
    radius: Tokens.radius.full(height)
    color: "transparent"

    Accessible.role: Accessible.Button
    Accessible.name: label
    Accessible.onPressAction: clicked()

    Icon {
        anchors.centerIn: parent
        path: root.icon
        size: root.iconSize
        strokeWidth: root.strokeWidth
        color: root.contentColor
    }

    StateLayer {
        contentColor: root.contentColor
        onClicked: root.clicked()
    }
}
