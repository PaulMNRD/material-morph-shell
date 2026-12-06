import QtQuick
import Quickshell
import qs.core
import qs.components
import qs.services

// Idle · compact (Island states artboard): workspaces · clock · Wi-Fi and
// battery, at the artboard's spacing (340 px wide with all parts
// shown).
IslandForm {
    id: root

    implicitWidth: Math.round(layout.implicitWidth)
    implicitHeight: Tokens.size.idleHeight

    readonly property int activeWorkspace: Compositor.activeWorkspaceId(root.screen)
    readonly property var workspaces: {
        const ids = Compositor.workspaceIds;
        const count = Math.max(Tokens.idle.minWorkspaces, root.activeWorkspace, ...ids);
        const list = [];
        for (let id = 1; id <= count; id++)
            list.push({
                active: id === root.activeWorkspace,
                occupied: ids.includes(id)
            });
        return list;
    }

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    // The groups sit Tokens.idle.groupGap apart; a hidden group takes no
    // space, so the island shrinks instead of leaving a hole.
    Row {
        id: layout

        anchors.verticalCenter: parent.verticalCenter
        leftPadding: Tokens.idle.paddingX
        rightPadding: Tokens.idle.paddingX
        spacing: Tokens.idle.groupGap

        Row {
            id: workspaceRow

            anchors.verticalCenter: parent.verticalCenter
            spacing: Tokens.idle.dotSpacing
            visible: Compositor.hasWorkspaces

            Accessible.role: Accessible.Graphic
            Accessible.name: `Workspace ${root.activeWorkspace} of ${root.workspaces.length}`

            Repeater {
                model: root.workspaces

                Rectangle {
                    required property var modelData

                    width: modelData.active ? Tokens.idle.dotActiveWidth : Tokens.idle.dotSize
                    height: Tokens.idle.dotSize
                    radius: Tokens.radius.full(height)
                    color: modelData.active ? Theme.m3primary : modelData.occupied ? Theme.m3workspaceOccupied : Theme.m3surfaceContainerHighest
                }
            }
        }

        StyledText {
            id: clockText

            anchors.verticalCenter: parent.verticalCenter
            textStyle: Tokens.type.label
            tabularNumbers: true
            text: Qt.formatDateTime(clock.date, Config.modules.idle.clockFormat)
        }

        Row {
            id: statusRow

            anchors.verticalCenter: parent.verticalCenter
            spacing: Tokens.idle.statusSpacing
            visible: wifiIcon.visible || batteryText.visible

            Icon {
                id: wifiIcon

                anchors.verticalCenter: parent.verticalCenter
                visible: Network.wifiConnected
                path: Icons.wifi
                strokeWidth: Tokens.icon.strokeBold
                Accessible.role: Accessible.Graphic
                Accessible.name: "Wi-Fi connected"
            }

            StyledText {
                id: batteryText

                anchors.verticalCenter: parent.verticalCenter
                visible: Battery.available
                textStyle: Tokens.type.labelSmall
                tabularNumbers: true
                text: `${Battery.percentage}%`
            }
        }
    }
}
