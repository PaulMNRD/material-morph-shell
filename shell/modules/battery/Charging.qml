import QtQuick
import qs.core
import qs.components
import qs.services

// Charging (Island states): bolt · "Charging" · battery bar · percentage.
IslandForm {
    id: root

    implicitWidth: Tokens.charging.width
    implicitHeight: Tokens.charging.height

    Row {
        anchors.fill: parent
        anchors.leftMargin: Tokens.charging.paddingX
        anchors.rightMargin: Tokens.charging.paddingX
        spacing: Tokens.charging.spacing

        Icon {
            id: bolt

            anchors.verticalCenter: parent.verticalCenter
            path: Icons.bolt
            size: Tokens.icon.compact
            strokeWidth: Tokens.icon.strokeThin
            color: Theme.m3success
            fillColor: Theme.m3success
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - bolt.width - bar.width - percent.width - 3 * parent.spacing
            textStyle: Tokens.type.labelMedium
            text: "Charging"
        }

        Rectangle {
            id: bar

            anchors.verticalCenter: parent.verticalCenter
            width: Tokens.charging.barWidth
            height: Tokens.charging.barHeight
            radius: Tokens.radius.full(height)
            color: Theme.m3surfaceContainerHigh
            clip: true

            Accessible.role: Accessible.ProgressBar
            Accessible.name: `Battery ${Battery.percentage} percent`

            Rectangle {
                width: parent.width * Battery.percentage / 100
                height: parent.height
                radius: parent.radius
                color: Theme.m3success
            }
        }

        StyledText {
            id: percent

            anchors.verticalCenter: parent.verticalCenter
            textStyle: Tokens.type.labelMedium
            tabularNumbers: true
            color: Theme.m3success
            text: `${Battery.percentage}%`
        }
    }
}
