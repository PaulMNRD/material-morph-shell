import QtQuick
import qs.core
import qs.services

// Screen recording: the split bubble beside the island while a screen
// capture runs. Clicking it runs modules.recording.stopCommand.
SplitProvider {
    providerId: "recording"
    enabled: Config.modules.recording.enabled && Recording.available
    active: Recording.active
    component: Component {
        Bubble {}
    }

    onClicked: Recording.stop()
}
