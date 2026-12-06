import QtQuick
import QtQuick.Layouts
import qs.core
import qs.components
import qs.services

// Volume OSD / Brightness OSD (Island states artboard): icon · slider · value.
// Brightness uses the `brightness` role instead of `primary`.
IslandForm {
    id: root

    property string mode: "volume"

    readonly property bool isVolume: mode === "volume"
    readonly property real level: isVolume ? Audio.volume : Brightness.value
    readonly property color accent: isVolume ? (Audio.muted ? Theme.m3onSurfaceVariant : Theme.m3primary) : Theme.m3brightness

    implicitWidth: Tokens.osd.width
    implicitHeight: Tokens.osd.height

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Tokens.osd.paddingX
        anchors.rightMargin: Tokens.osd.paddingX
        spacing: Tokens.osd.spacing

        Icon {
            path: root.isVolume ? (Audio.muted ? Icons.volumeMuted : Icons.volume) : Icons.sun
            size: Tokens.icon.medium
            color: root.isVolume ? Theme.m3onSurface : Theme.m3brightness
        }

        SplitSlider {
            Layout.fillWidth: true
            value: root.level
            color: root.accent
            sliderStyle: Tokens.slider.osd

            Accessible.role: Accessible.Indicator
            Accessible.name: `${root.isVolume ? "Volume" : "Brightness"} ${Math.round(root.level * 100)} percent`
        }

        StyledText {
            Layout.preferredWidth: Tokens.osd.valueWidth
            horizontalAlignment: Text.AlignRight
            textStyle: Tokens.type.labelMedium
            tabularNumbers: true
            text: Math.round(root.level * 100)
        }
    }
}
