import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: bar

    required property ShellScreen modelData
    readonly property bool overlayOpen: panel.visible || calendar.visible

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

    Island {
        anchors.left: parent.left

        Workspaces {
            screen: bar.screen
        }
    }

    Island {
        anchors.horizontalCenter: parent.horizontalCenter

        Clock {
            onClicked: calendar.visible = !calendar.visible
        }

        NowPlaying {}
    }

    Row {
        anchors.right: parent.right
        spacing: 8

        Island {
            visible: !tray.empty

            Tray {
                id: tray
            }
        }

        Status {
            id: status

            open: panel.visible
            onClicked: panel.visible = !panel.visible
        }
    }

    Panel {
        id: panel

        screen: bar.screen
        offset: Theme.spacingBarTop + bar.implicitHeight + 8
    }

    Overlay {
        id: calendar

        screen: bar.screen
        offset: Theme.spacingBarTop + bar.implicitHeight + 8
        onVisibleChanged: if (visible)
            month.offset = 0

        Calendar {
            id: month
        }
    }
}
