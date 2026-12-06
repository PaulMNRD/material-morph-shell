import QtQuick
import qs.core
import qs.components
import qs.services

// Low battery (Island states): the island turns `error`; battery icon ·
// "12% · about 25 min left" · "Power saver". Clicking outside the button
// dismisses it.
IslandForm {
    id: root

    signal dismissed

    implicitWidth: Tokens.lowBattery.width
    implicitHeight: Tokens.lowBattery.height
    islandColor: Theme.m3error
    outlined: false

    Row {
        anchors.fill: parent
        anchors.leftMargin: Tokens.lowBattery.paddingLeft
        anchors.rightMargin: Tokens.lowBattery.paddingRight
        spacing: Tokens.lowBattery.spacing

        Icon {
            id: icon

            anchors.verticalCenter: parent.verticalCenter
            path: Icons.battery
            size: Tokens.icon.compact
            strokeWidth: Tokens.icon.strokeBold
            color: Theme.m3onError
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - icon.width - (saver.visible ? saver.width + parent.spacing : 0) - parent.spacing
            textStyle: Tokens.type.labelMedium
            tabularNumbers: true
            color: Theme.m3onError
            elide: Text.ElideRight
            text: {
                const left = Battery.timeLeftText();
                return left ? `${Battery.percentage}% · ${left}` : `${Battery.percentage}%`;
            }

            TapHandler {
                onTapped: root.dismissed()
            }
        }

        TextButton {
            id: saver

            anchors.verticalCenter: parent.verticalCenter
            visible: Battery.powerProfilesAvailable && !Battery.powerSaverActive
            height: Tokens.lowBattery.buttonHeight
            paddingX: Tokens.lowBattery.buttonPaddingX
            textStyle: Tokens.type.buttonSmall
            color: Theme.m3surface
            contentColor: Theme.m3error
            text: "Power saver"
            onClicked: Battery.enablePowerSaver()
        }
    }
}
