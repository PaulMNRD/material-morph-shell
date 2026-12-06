import QtQuick
import qs.core

// Idle: the fallback state. Always active, lowest priority.
IslandProvider {
    providerId: "idle"
    active: true
    priority: 0
    kind: IslandProvider.Kind.Persistent
    compactComponent: Component {
        Compact {}
    }
}
