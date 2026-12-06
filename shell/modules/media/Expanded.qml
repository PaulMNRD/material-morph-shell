import QtQuick
import qs.core
import qs.components
import qs.services

// Media · hover (Island states): art, title, artist, controls; progress below.
IslandForm {
    id: root

    implicitWidth: Tokens.media.expandedWidth
    implicitHeight: Tokens.media.expandedHeight
    islandRadius: Tokens.radius.islandMedium

    Column {
        anchors.fill: parent
        anchors.margins: Tokens.media.expandedPadding
        spacing: Tokens.media.expandedSpacing

        Row {
            width: parent.width
            spacing: Tokens.media.headerSpacing

            AlbumArt {
                id: art

                anchors.verticalCenter: parent.verticalCenter
                size: Tokens.media.expandedArt
                radius: Tokens.media.artRadius
                source: Media.artUrl
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - art.width - controls.width - 2 * parent.spacing
                spacing: Tokens.media.textSpacing

                StyledText {
                    width: parent.width
                    textStyle: Tokens.type.titleSmall
                    elide: Text.ElideRight
                    text: Media.title
                }

                StyledText {
                    width: parent.width
                    visible: text !== ""
                    textStyle: Tokens.type.body
                    color: Theme.m3onSurfaceVariant
                    elide: Text.ElideRight
                    text: Media.artist
                }
            }

            Row {
                id: controls

                anchors.verticalCenter: parent.verticalCenter
                spacing: Tokens.media.controlSpacing

                IconButton {
                    anchors.verticalCenter: parent.verticalCenter
                    implicitHeight: Tokens.media.skipSize
                    icon: Icons.prev
                    label: "Previous"
                    enabled: Media.player?.canGoPrevious ?? false
                    opacity: enabled ? 1 : Tokens.state.disabled
                    onClicked: Media.previous()
                }

                IconButton {
                    anchors.verticalCenter: parent.verticalCenter
                    implicitWidth: Tokens.media.playWidth
                    implicitHeight: Tokens.media.playHeight
                    radius: Tokens.radius.primaryAction
                    color: Theme.m3primary
                    contentColor: Theme.m3onPrimary
                    icon: Media.playing ? Icons.pause : Icons.play
                    iconSize: Tokens.icon.medium
                    strokeWidth: Tokens.icon.strokeHeavy
                    label: Media.playing ? "Pause" : "Play"
                    onClicked: Media.togglePlaying()
                }

                IconButton {
                    anchors.verticalCenter: parent.verticalCenter
                    implicitHeight: Tokens.media.skipSize
                    icon: Icons.next
                    label: "Next"
                    enabled: Media.player?.canGoNext ?? false
                    opacity: enabled ? 1 : Tokens.state.disabled
                    onClicked: Media.next()
                }
            }
        }

        Row {
            width: parent.width
            spacing: Tokens.media.progressSpacing

            StyledText {
                id: elapsed

                anchors.verticalCenter: parent.verticalCenter
                textStyle: Tokens.type.caption
                color: Theme.m3onSurfaceVariant
                tabularNumbers: true
                text: Media.formatTime(Media.position)
            }

            WavyProgress {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - elapsed.width - total.width - 2 * parent.spacing
                value: Media.progress

                Accessible.role: Accessible.ProgressBar
                Accessible.name: `Playback ${elapsed.text} of ${total.text}`
            }

            StyledText {
                id: total

                anchors.verticalCenter: parent.verticalCenter
                textStyle: Tokens.type.caption
                color: Theme.m3onSurfaceVariant
                tabularNumbers: true
                text: Media.formatTime(Media.length)
            }
        }
    }
}
