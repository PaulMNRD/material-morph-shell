import QtQuick
import Quickshell

// Base type of every island view (compact or expanded form). The island sets
// `screen`; the form sets its implicitWidth / implicitHeight, which size the
// island container.
Item {
    property ShellScreen screen: null
    // Corner radius of the island while this form is shown.
    property real islandRadius: Tokens.radius.full(implicitHeight)
    // The 1 px surfaceContainerHigh ring of the artboards. Off for forms with
    // a coloured background (Low battery).
    property bool outlined: true
    // Island background while this form is shown (Low battery: error).
    property color islandColor: Theme.m3surface
    // Set while the form needs the keyboard (notification reply); the island
    // takes keyboard focus, and gives it back when this turns false.
    property bool wantsKeyboard: false
}
