import QtQuick
import QtQuick.Shapes
import qs.core

// A stroked line icon from core/Icons.qml. The path is drawn on the design's
// 24 × 24 grid and scaled as a whole, stroke included, like an SVG viewBox.
Item {
    id: root

    property string path
    property color color: Theme.m3onSurface
    property real size: Tokens.icon.small
    property real strokeWidth: Tokens.icon.stroke
    // Filled icons (Charging bolt) set this to their colour.
    property color fillColor: "transparent"

    implicitWidth: size
    implicitHeight: size

    Shape {
        width: Tokens.icon.grid
        height: Tokens.icon.grid
        scale: root.size / Tokens.icon.grid
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: root.color
            strokeWidth: root.strokeWidth
            fillColor: root.fillColor
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            PathSvg {
                path: root.path
            }
        }
    }
}
