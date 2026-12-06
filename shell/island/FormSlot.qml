pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.core

// Holds one island form and plays its half of the content swap ("Motion · the
// morph"): fading out, or fading and scaling in after a delay. The island
// alternates between two slots so the old form can fade while the new one
// arrives.
Item {
    id: root

    property Component component: null
    property ShellScreen screen: null
    readonly property IslandForm form: loader.item as IslandForm

    width: form?.implicitWidth ?? 0
    height: form?.implicitHeight ?? 0

    // Show `next`. With `animate`, after the swap-in delay; otherwise at once.
    function enter(next: Component, animate: bool): void {
        leave.stop();
        arrive.stop();
        root.component = next;
        if (animate) {
            root.opacity = 0;
            root.scale = Tokens.motion.swapInScale;
            arrive.start();
        } else {
            root.opacity = 1;
            root.scale = 1;
        }
    }

    // Fade out, then unload.
    function exit(): void {
        arrive.stop();
        leave.start();
    }

    Loader {
        id: loader

        anchors.fill: parent
        sourceComponent: root.component
    }

    Binding {
        target: root.form
        property: "screen"
        value: root.screen
        when: root.form !== null
    }

    SequentialAnimation {
        id: arrive

        PauseAnimation {
            duration: Tokens.motion.swapInDelay
        }

        ParallelAnimation {
            NumberAnimation {
                target: root
                property: "opacity"
                to: 1
                duration: Tokens.motion.swapIn.duration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Tokens.motion.swapIn.curve
            }

            NumberAnimation {
                target: root
                property: "scale"
                to: 1
                duration: Tokens.motion.swapIn.duration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Tokens.motion.swapIn.curve
            }
        }
    }

    NumberAnimation {
        id: leave

        target: root
        property: "opacity"
        to: 0
        duration: Tokens.motion.swapOut.duration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Tokens.motion.swapOut.curve
        onFinished: root.component = null
    }
}
