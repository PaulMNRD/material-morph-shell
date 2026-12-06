import QtQuick
import Quickshell.Widgets
import qs.core

// Track artwork, clipped to `radius`. Until the image loads (or when there is
// none) it shows the design's placeholder.
ClippingRectangle {
    id: root

    property string source
    property real size: Tokens.media.expandedArt

    implicitWidth: size
    implicitHeight: size
    color: Theme.m3tertiary

    Rectangle {
        x: root.size * Tokens.art.discX
        y: root.size * Tokens.art.discY
        width: root.size * Tokens.art.discSize
        height: width
        radius: Tokens.radius.full(height)
        color: Theme.m3primary
        visible: image.status !== Image.Ready
    }

    Rectangle {
        x: root.size * Tokens.art.holeX
        y: root.size * Tokens.art.holeY
        width: root.size * Tokens.art.holeSize
        height: width
        radius: Tokens.radius.full(height)
        color: Theme.m3surface
        visible: image.status !== Image.Ready && root.size >= Tokens.art.holeMinSize
    }

    Image {
        id: image

        anchors.fill: parent
        source: root.source
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize.width: root.size * 2
        sourceSize.height: root.size * 2
    }
}
