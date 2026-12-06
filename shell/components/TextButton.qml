import QtQuick
import qs.core

// A pill button with a text label (notification actions, "Power saver").
Rectangle {
    id: root

    property string text
    property color contentColor: Theme.m3onSurface
    property int paddingX: Tokens.notification.buttonPaddingX
    property Tokens.TypeStyle textStyle: Tokens.type.button

    signal clicked

    implicitWidth: label.implicitWidth + 2 * paddingX
    radius: Tokens.radius.full(height)
    color: Theme.m3surfaceContainerHigh

    Accessible.role: Accessible.Button
    Accessible.name: text
    Accessible.onPressAction: clicked()

    StyledText {
        id: label

        anchors.centerIn: parent
        text: root.text
        textStyle: root.textStyle
        color: root.contentColor
    }

    StateLayer {
        contentColor: root.contentColor
        onClicked: root.clicked()
    }
}
