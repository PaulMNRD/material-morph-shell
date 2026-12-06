pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland

// Compositor abstraction. Tier 1 (Hyprland) has workspaces; on other
// compositors the workspace features report themselves unavailable.
Singleton {
    id: root

    readonly property bool isHyprland: (Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE") ?? "") !== ""
    readonly property bool hasWorkspaces: isHyprland

    // Ids of the regular (numbered, non-special) workspaces that exist.
    readonly property var workspaceIds: isHyprland ? Hyprland.workspaces.values.map(w => w.id).filter(id => id > 0) : []

    // Output name of the focused monitor. Without Hyprland: the first screen.
    readonly property string focusedScreenName: (isHyprland ? Hyprland.focusedMonitor?.name : "") || (Quickshell.screens[0]?.name ?? "")

    // Id of the workspace shown on `screen`, or -1.
    function activeWorkspaceId(screen: ShellScreen): int {
        if (!isHyprland || !screen)
            return -1;
        return Hyprland.monitorFor(screen)?.activeWorkspace?.id ?? -1;
    }

    Component.onCompleted: {
        if (!isHyprland)
            console.warn("[compositor] not running under Hyprland; workspaces are disabled");
    }
}
