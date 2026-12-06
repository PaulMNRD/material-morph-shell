import QtQuick
import qs.core
import qs.components
import qs.services

// Split · screen recording (Island states): red dot · elapsed time.
Item {
    implicitWidth: Tokens.split.width
    implicitHeight: Tokens.split.height

    Accessible.role: Accessible.Button
    Accessible.name: `Stop recording, ${Recording.elapsedText}`

    Row {
        anchors.centerIn: parent
        spacing: Tokens.split.spacing

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: Tokens.split.dotSize
            height: width
            radius: Tokens.radius.full(height)
            color: Theme.m3error
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            textStyle: Tokens.type.labelMedium
            tabularNumbers: true
            text: Recording.elapsedText
        }
    }
}
