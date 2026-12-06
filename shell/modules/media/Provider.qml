import QtQuick
import qs.core
import qs.services

// Media: while an MPRIS player plays. Hover expands it; the wheel seeks.
IslandProvider {
    id: root

    // Seconds per wheel notch.
    readonly property real seekStep: 5

    providerId: "media"
    kind: IslandProvider.Kind.Persistent
    enabled: Config.modules.media.enabled && Media.player !== null
    priority: Config.modules.media.priority
    // Stays while hovered after pausing, so the controls don't vanish under
    // the pointer.
    active: Media.playing || (IslandState.hovered && IslandState.current === root)

    compactComponent: Component {
        Compact {}
    }
    expandedComponent: Component {
        Expanded {}
    }

    onScrolled: steps => Media.seekBy(steps * root.seekStep)
}
