pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Services.Pipewire
import qs.core
import qs.components
import qs.services

// Media · compact (Island states): art · "Title · Artist" · level bars.
IslandForm {
    id: root

    implicitWidth: Tokens.media.compactWidth
    implicitHeight: Tokens.media.compactHeight

    // Output level, 0–1, shaped so quiet passages still move the bars.
    readonly property real level: Math.min(1, Math.sqrt(peaks.peak) * Tokens.media.levelGain)

    PwNodePeakMonitor {
        id: peaks

        node: Audio.sink
        enabled: root.visible && Media.playing
    }

    Row {
        anchors.fill: parent
        anchors.leftMargin: Tokens.media.compactPaddingLeft
        anchors.rightMargin: Tokens.media.compactPaddingRight
        spacing: Tokens.media.compactSpacing

        AlbumArt {
            anchors.verticalCenter: parent.verticalCenter
            size: Tokens.media.compactArt
            radius: Tokens.radius.full(size)
            source: Media.artUrl
        }

        // Title in label weight, " · Artist" in regular weight, one line.
        Item {
            id: textBox

            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - x - bars.width - parent.spacing
            height: title.implicitHeight
            clip: true

            StyledText {
                id: title

                width: Math.min(implicitWidth, textBox.width - Math.min(artist.implicitWidth, textBox.width * Tokens.media.artistMinShare))
                textStyle: Tokens.type.labelMedium
                elide: Text.ElideRight
                text: Media.title
            }

            StyledText {
                id: artist

                x: title.width
                width: textBox.width - x
                visible: Media.artist !== ""
                textStyle: Tokens.type.body
                color: Theme.m3onSurfaceVariant
                elide: Text.ElideRight
                text: ` · ${Media.artist}`
            }
        }

        Row {
            id: bars

            anchors.verticalCenter: parent.verticalCenter
            height: Tokens.media.barMaxHeight
            spacing: Tokens.media.barSpacing

            Accessible.role: Accessible.Graphic
            Accessible.name: Media.playing ? "Playing" : "Paused"

            Repeater {
                model: Tokens.media.barWeights

                Rectangle {
                    required property real modelData

                    anchors.verticalCenter: parent.verticalCenter
                    width: Tokens.media.barWidth
                    height: Math.max(Tokens.media.barMinHeight, Tokens.media.barMaxHeight * root.level * modelData)
                    radius: Tokens.media.barRadius
                    color: Theme.m3primary

                    Behavior on height {
                        NumberAnimation {
                            duration: Tokens.media.barSmoothing
                        }
                    }
                }
            }
        }
    }
}
