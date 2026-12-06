import QtQuick
import Quickshell
import qs.core
import qs.components
import qs.services

// Idle · compact (Island states artboard): workspaces · clock · Wi-Fi and
// battery, laid out like CSS `justify-content: space-between`.
IslandForm {
    id: root

    implicitWidth: Tokens.size.idleWidth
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

    Row {
        id: workspaceRow

        anchors.left: parent.left
        anchors.leftMargin: Tokens.idle.paddingX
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

        readonly property real leftEdge: workspaceRow.visible ? workspaceRow.x + workspaceRow.width : Tokens.idle.paddingX
        readonly property real rightEdge: statusRow.visible ? statusRow.x : root.width - Tokens.idle.paddingX

        x: Math.round(leftEdge + (rightEdge - leftEdge - width) / 2)
        anchors.verticalCenter: parent.verticalCenter
        textStyle: Tokens.type.label
        tabularNumbers: true
        text: Qt.formatDateTime(clock.date, Config.modules.idle.clockFormat)
    }

    Row {
        id: statusRow

        anchors.right: parent.right
        anchors.rightMargin: Tokens.idle.paddingX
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
