import QtQuick
import QtQuick.Shapes
import qs.core

// Media progress: the played part is a wave, the rest a straight track, with
// a gap between them (Media · hover, Dashboard).
Item {
    id: root

    // 0–1.
    property real value: 0
    property color color: Theme.m3primary
    property color trackColor: Theme.m3surfaceContainerHighest

    readonly property real stroke: Tokens.media.progressStroke
    readonly property real inset: stroke / 2
    readonly property real mid: height / 2
    readonly property real playedEnd: inset + Math.max(0, Math.min(1, value)) * (width - 2 * inset)

    // Quadratic arcs like the design's SVG: "q λ/4 ∓2a λ/2 0" per half period.
    readonly property string wavePath: {
        const half = Tokens.media.waveLength / 2;
        const lift = 2 * Tokens.media.waveAmplitude;
        let path = `M${inset} ${mid}`;
        let x = inset;
        let up = true;
        while (x + half <= playedEnd) {
            path += ` q${half / 2} ${up ? -lift : lift} ${half} 0`;
            x += half;
            up = !up;
        }
        if (x < playedEnd)
            path += ` L${playedEnd} ${mid}`;
        return path;
    }

    implicitHeight: Tokens.media.progressHeight

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: root.value > 0 ? root.color : "transparent"
            strokeWidth: root.stroke
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            PathSvg {
                path: root.wavePath
            }
        }

        ShapePath {
            readonly property real start: root.value > 0 ? root.playedEnd + Tokens.media.progressGap : root.inset

            strokeColor: start < root.width - root.inset ? root.trackColor : "transparent"
            strokeWidth: root.stroke
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            startX: start
            startY: root.mid

            PathLine {
                x: root.width - root.inset
                y: root.mid
            }
        }
    }
}
