import QtQuick

// A module that may take the island (AGENTS.md §7.1). Subclass it in
// modules/<name>/Provider.qml and instantiate it once in shell.qml; it
// registers itself with IslandState.
QtObject {
    id: root

    enum Kind {
        Persistent,
        Transient,
        User
    }

    // Unique name, e.g. "idle". (`id` is reserved in QML.)
    required property string providerId
    // false when the module is disabled in config or its service is missing.
    property bool enabled: true
    // true while the provider wants the island.
    property bool active: false
    property int priority: 0
    property int kind: IslandProvider.Kind.Persistent
    // Transient providers only: how long they hold the island, in ms.
    property int timeout: 0

    // Views, each an IslandForm.
    property Component compactComponent: null
    property Component expandedComponent: null

    // Activation order, for "most recently activated wins" on priority ties.
    property int activatedAt: 0

    onActiveChanged: {
        if (active)
            activatedAt = IslandState.nextActivation();
    }

    Component.onCompleted: IslandState.register(root)
}
