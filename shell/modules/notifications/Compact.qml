pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs.core
import qs.components

// Notification (Island states): icon · app line · summary · body, then the
// action buttons on the right, the last one in the primary style. With an
// inline reply, a "Reply" button turns the button row into a text field.
IslandForm {
    id: root

    required property var provider
    readonly property Notification notification: provider.notification
    readonly property var actions: (notification?.actions ?? []).filter(a => a.identifier !== "default" && a.identifier !== "inline-reply")
    readonly property bool canReply: notification?.hasInlineReply ?? false
    readonly property int buttonCount: Math.min(Tokens.notification.maxButtons, actions.length + (canReply ? 1 : 0))
    readonly property bool hasButtons: buttonCount > 0 || provider.replying

    implicitWidth: Tokens.notification.width
    implicitHeight: hasButtons ? Tokens.notification.height : Tokens.notification.heightNoActions
    islandRadius: Tokens.radius.islandMedium
    wantsKeyboard: provider.replying

    Column {
        anchors.fill: parent
        anchors.leftMargin: Tokens.notification.paddingX
        anchors.rightMargin: Tokens.notification.paddingX
        anchors.topMargin: Tokens.notification.paddingY
        anchors.bottomMargin: Tokens.notification.paddingY
        spacing: Tokens.notification.spacing

        Item {
            width: parent.width
            height: header.implicitHeight

            Row {
                id: header

                width: parent.width
                spacing: Tokens.notification.spacing

                // The notification's image (e.g. the sender's avatar), else
                // the design's message glyph.
                Rectangle {
                    width: Tokens.notification.iconSize
                    height: width
                    radius: Tokens.radius.full(height)
                    color: Theme.m3primaryContainer

                    Icon {
                        anchors.centerIn: parent
                        visible: avatar.status !== Image.Ready
                        path: Icons.message
                        size: Tokens.icon.medium
                        color: Theme.m3primary
                    }

                    ClippingRectangle {
                        anchors.fill: parent
                        radius: parent.radius
                        color: "transparent"
                        visible: avatar.status === Image.Ready

                        Image {
                            id: avatar

                            anchors.fill: parent
                            source: root.notification ? root.notification.image : ""
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                        }
                    }
                }

                Column {
                    width: parent.width - x
                    spacing: Tokens.notification.textSpacing

                    StyledText {
                        width: parent.width
                        textStyle: Tokens.type.caption
                        color: Theme.m3onSurfaceVariant
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                        text: `${root.notification?.appName || "Notification"} · now`
                    }

                    StyledText {
                        width: parent.width
                        textStyle: Tokens.type.label
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                        text: root.notification?.summary ?? ""
                    }

                    StyledText {
                        width: parent.width
                        visible: text !== ""
                        textStyle: Tokens.type.body
                        color: Theme.m3supportingText
                        elide: Text.ElideRight
                        maximumLineCount: 1
                        textFormat: Text.PlainText
                        text: (root.notification ? root.notification.body : "").replace(/\s*\n\s*/g, " ")
                    }
                }
            }

            // Clicking the content runs the default action and closes.
            TapHandler {
                onTapped: root.provider.invokeDefault()
            }
        }

        Row {
            anchors.right: parent.right
            visible: root.hasButtons && !root.provider.replying
            spacing: Tokens.notification.buttonSpacing

            Repeater {
                model: root.actions.slice(0, root.buttonCount - (root.canReply ? 1 : 0))

                TextButton {
                    required property NotificationAction modelData
                    required property int index

                    readonly property bool primary: !root.canReply && index === root.buttonCount - 1

                    height: Tokens.notification.buttonHeight
                    text: modelData.text
                    color: primary ? Theme.m3primary : Theme.m3surfaceContainerHigh
                    contentColor: primary ? Theme.m3onPrimary : Theme.m3onSurface
                    onClicked: root.provider.invoke(modelData)
                }
            }

            TextButton {
                visible: root.canReply
                height: Tokens.notification.buttonHeight
                text: "Reply"
                color: Theme.m3primary
                contentColor: Theme.m3onPrimary
                onClicked: root.provider.replying = true
            }
        }

        // Inline reply: a field in the button row (not drawn in the design).
        Row {
            width: parent.width
            visible: root.provider.replying
            spacing: Tokens.notification.buttonSpacing

            Rectangle {
                width: parent.width - send.width - parent.spacing
                height: Tokens.notification.buttonHeight
                radius: Tokens.radius.full(height)
                color: Theme.m3surfaceContainerHigh

                TextInput {
                    id: field

                    anchors.fill: parent
                    anchors.leftMargin: Tokens.notification.buttonPaddingX
                    anchors.rightMargin: Tokens.notification.buttonPaddingX
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    color: Theme.m3onSurface
                    selectionColor: Theme.m3primaryContainer
                    font.family: Tokens.fontFamily
                    font.pixelSize: Tokens.type.body.size
                    // Inside a Loader a static `focus` doesn't reach the
                    // window: take focus explicitly once the island has the
                    // keyboard.
                    readonly property bool wanted: root.provider.replying && visible
                    onWantedChanged: if (wanted)
                        Qt.callLater(forceActiveFocus)

                    Accessible.role: Accessible.EditableText
                    Accessible.name: root.notification?.inlineReplyPlaceholder || "Reply"

                    onAccepted: {
                        if (text.trim() !== "")
                            root.provider.reply(text);
                    }
                    Keys.onEscapePressed: root.provider.replying = false

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: field.text === ""
                        textStyle: Tokens.type.body
                        color: Theme.m3onSurfaceVariant
                        text: root.notification?.inlineReplyPlaceholder || "Reply"
                    }
                }
            }

            TextButton {
                id: send

                height: Tokens.notification.buttonHeight
                text: "Send"
                color: Theme.m3primary
                contentColor: Theme.m3onPrimary
                enabled: field.text.trim() !== ""
                opacity: enabled ? 1 : Tokens.state.disabled
                onClicked: root.provider.reply(field.text)
            }
        }
    }
}
