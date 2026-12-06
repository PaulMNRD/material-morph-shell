pragma Singleton

import QtQuick
import Quickshell

// Arbitration between providers (AGENTS.md §7): the island shows the enabled,
// active provider with the highest priority; on a tie the most recently
// activated one wins. `idle` is always active at priority 0, so there is
// always a current provider once it has registered.
Singleton {
    id: root

    property var providers: []
    property int activationCounter: 0

    // true while the pointer is on an island.
    property bool hovered: false

    // Best provider overall.
    readonly property IslandProvider current: pick(true)
    // Best provider that is not transient: what islands show on monitors that
    // don't get transient events (config island.transientsOnFocusedOnly).
    readonly property IslandProvider currentPersistent: pick(false)

    function pick(includeTransient: bool): IslandProvider {
        let best = null;
        for (const p of root.providers) {
            if (!p.enabled || !p.active)
                continue;
            if (!includeTransient && p.kind === IslandProvider.Kind.Transient)
                continue;
            if (!best || p.priority > best.priority || (p.priority === best.priority && p.activatedAt > best.activatedAt))
                best = p;
        }
        return best;
    }

    // Split bubble (AGENTS.md §7.2): at most one, the first registered split
    // provider that is enabled and active.
    property var splitProviders: []
    readonly property SplitProvider split: splitProviders.find(p => p.enabled && p.active) ?? null

    function registerSplit(provider: SplitProvider): void {
        root.splitProviders = root.splitProviders.concat([provider]);
    }

    function register(provider: IslandProvider): void {
        if (root.providers.some(p => p.providerId === provider.providerId)) {
            console.warn(`[island] provider "${provider.providerId}" registered twice; ignoring the second`);
            return;
        }
        root.providers = root.providers.concat([provider]);
    }

    function nextActivation(): int {
        return ++root.activationCounter;
    }
}
