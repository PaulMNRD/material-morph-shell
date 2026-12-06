pragma ComponentBehavior: Bound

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
    // Transient providers only: how long they hold the island after the last
    // trigger(), in ms. The countdown pauses while the pointer is on the
    // island showing this provider.
    property int timeout: 0
    // Transient providers only: true holds the island until it turns false
    // (critical notification, reply in progress).
    property bool pinned: false

    // Views, each an IslandForm.
    property Component compactComponent: null
    property Component expandedComponent: null

    // Activation order, for "most recently activated wins" on priority ties.
    property int activatedAt: 0

    // Wheel over the island while this provider shows; `steps` is +1 per
    // notch up, -1 per notch down (fractional for touchpads).
    signal scrolled(real steps)

    // Transient providers: take the island, or keep it longer if already
    // holding it (each new event restarts the countdown).
    function trigger(): void {
        if (!root.active)
            root.active = true;
        else if (root.holding)
            holdTimer.restart();
    }

    // Transient and counting down (not paused by hover).
    readonly property bool holding: active && kind === IslandProvider.Kind.Transient && !pinned && !(IslandState.hovered && IslandState.current === root)
    onHoldingChanged: holding ? holdTimer.restart() : holdTimer.stop()

    onActiveChanged: {
        if (active)
            activatedAt = IslandState.nextActivation();
    }

    readonly property Timer holdTimer: Timer {
        interval: root.timeout
        onTriggered: root.active = false
    }

    Component.onCompleted: IslandState.register(root)
}
