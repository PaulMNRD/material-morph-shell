import QtQuick
import qs.core

// The design's slider: a filled bar, a tall thin handle, then the track,
// each separated by a gap (`gap` on both sides of the handle). Display only.
Item {
    id: root

    // 0–1; values outside are clamped.
    property real value: 0
    property color color: Theme.m3primary
    property color trackColor: Theme.m3surfaceContainerHighest
    property Tokens.SliderStyle sliderStyle: Tokens.slider.osd

    readonly property real clamped: Math.max(0, Math.min(1, value))
    readonly property Tokens.SliderStyle s: sliderStyle

    implicitHeight: s.handleHeight

    Rectangle {
        id: bar

        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(root.clamped * root.width, root.width - root.s.handleWidth - root.s.gap)
        height: root.s.barHeight
        visible: width > 0
        color: root.color
        topLeftRadius: root.s.outerRadius
        bottomLeftRadius: root.s.outerRadius
        topRightRadius: root.s.innerRadius
        bottomRightRadius: root.s.innerRadius
    }

    Rectangle {
        id: handle

        x: bar.visible ? bar.width + root.s.gap : 0
        anchors.verticalCenter: parent.verticalCenter
        width: root.s.handleWidth
        height: root.s.handleHeight
        radius: Tokens.radius.full(width)
        color: root.color
    }

    Rectangle {
        x: handle.x + handle.width + root.s.gap
        anchors.verticalCenter: parent.verticalCenter
        width: root.width - x
        height: root.s.barHeight
        visible: width > 0
        color: root.trackColor
        topLeftRadius: root.s.innerRadius
        bottomLeftRadius: root.s.innerRadius
        topRightRadius: root.s.outerRadius
        bottomRightRadius: root.s.outerRadius
    }
}
