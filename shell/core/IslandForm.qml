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
}
