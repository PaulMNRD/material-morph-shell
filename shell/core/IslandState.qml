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

    readonly property IslandProvider current: {
        let best = null;
        for (const p of providers) {
            if (!p.enabled || !p.active)
                continue;
            if (!best || p.priority > best.priority || (p.priority === best.priority && p.activatedAt > best.activatedAt))
                best = p;
        }
        return best;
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
