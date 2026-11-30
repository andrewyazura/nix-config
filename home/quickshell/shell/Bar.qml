import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: bar

    required property ShellScreen modelData

    screen: modelData
    anchors {
        top: true
        left: true
        right: true
    }
    margins {
        top: Theme.spacingBarTop
        left: Theme.spacingEdge
        right: Theme.spacingEdge
    }
    implicitHeight: 34
    color: "transparent"
    WlrLayershell.namespace: "quickshell:bar"

    Rectangle {
        anchors.fill: parent
        color: Theme.bg
        radius: Theme.radiusBar
        border.width: Theme.borderPanel
        border.color: Theme.overlay
    }

    Workspaces {
        anchors.left: parent.left
        anchors.leftMargin: Theme.borderPanel + 10
        anchors.verticalCenter: parent.verticalCenter
        screen: bar.screen
    }

    Clock {
        anchors.centerIn: parent
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: Theme.borderPanel + 6
        anchors.verticalCenter: parent.verticalCenter

        Language {}

        Network {}

        Microphone {}

        Volume {}

        Loader {
            active: Config.battery
            sourceComponent: Battery {}
        }

        GitHub {}

        Power {}
    }
}
