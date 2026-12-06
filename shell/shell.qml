import QtQuick
import Quickshell
import qs.island
import qs.modules.idle as Idle

ShellRoot {
    // Providers, one instance each; they register with IslandState.
    Idle.Provider {}

    Variants {
        model: Quickshell.screens

        Island {}
    }
}
