import QtQuick

// A live activity shown in the split bubble beside the island (screen
// recording). Instantiate once in shell.qml; it registers with IslandState.
QtObject {
    id: root

    required property string providerId
    property bool enabled: true
    property bool active: false
    // The bubble's content; its root sets implicitWidth / implicitHeight.
    property Component component: null

    signal clicked

    Component.onCompleted: IslandState.registerSplit(root)
}
