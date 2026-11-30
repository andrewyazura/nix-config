import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland

WlSessionLockSurface {
    id: surface

    required property var context

    readonly property bool failed: context.failure !== "" && input.text === ""

    color: Theme.bg

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    Image {
        anchors.fill: parent
        source: Theme.wallpaper
        fillMode: Image.PreserveAspectCrop
    }

    NixosChase {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -215
        logoHeight: 440
    }

    Text {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 190
        text: Qt.formatTime(clock.date, "HH:mm")
        color: Theme.bright
        font.family: "JetBrainsMono Nerd Font"
        font.weight: Font.DemiBold
        font.pointSize: 120
    }

    Text {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 300
        text: Qt.formatDate(clock.date, "dddd dd MMMM").toUpperCase()
        color: Theme.text
        font.family: "JetBrainsMono Nerd Font"
        font.pointSize: 18
        font.weight: Font.DemiBold
        font.letterSpacing: 8
        layer.enabled: true
        layer.effect: Shadow {}
    }

    Text {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 348
        text: Quickshell.env("USER")
        color: Theme.text
        font.family: "JetBrainsMono Nerd Font"
        font.pointSize: 16
        font.weight: Font.DemiBold
        layer.enabled: true
        layer.effect: Shadow {}
    }

    Rectangle {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 410
        width: 380
        height: 50
        radius: height / 2
        color: Theme.bg
        border.width: 1
        border.color: surface.context.checking ? Theme.accentAlt : surface.failed ? Theme.red : Theme.overlay

        TextInput {
            id: input

            anchors.fill: parent
            focus: true
            opacity: 0
            echoMode: TextInput.Password
            readOnly: surface.context.checking
            text: surface.context.password
            onTextEdited: {
                surface.context.failure = "";
                surface.context.password = text;
            }
            onAccepted: surface.context.submit()
        }

        Row {
            anchors.centerIn: parent
            spacing: 2

            Repeater {
                model: input.text.length

                Rectangle {
                    width: 12
                    height: 12
                    radius: 6
                    color: Theme.text
                }
            }
        }

        Text {
            anchors.centerIn: parent
            visible: input.text === ""
            textFormat: Text.StyledText
            font.family: "JetBrainsMono Nerd Font"
            font.pointSize: 12
            font.weight: Font.DemiBold
            color: surface.failed ? Theme.red : Theme.text
            text: surface.failed ? `󰀦&nbsp;&nbsp;${surface.context.failure}` : `<font color="${Theme.accent}">󰌾</font>&nbsp;&nbsp;<font color="${Theme.subtle}">password</font>`
        }
    }

    component Shadow: MultiEffect {
        shadowEnabled: true
        shadowColor: Theme.bg
        shadowBlur: 1
        blurMax: 12
        shadowHorizontalOffset: 0
        shadowVerticalOffset: 0
    }
}
