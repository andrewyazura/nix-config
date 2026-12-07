import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: bar

    required property ShellScreen modelData
    readonly property bool overlayOpen: panel.visible || calendar.visible || song.visible || trayMenu.visible || launcher.visible
    property alias launcherOpen: launcher.visible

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
        id: centre

        anchors.horizontalCenter: parent.horizontalCenter

        Clock {
            id: clock

            onClicked: calendar.visible = !calendar.visible
        }

        NowPlaying {
            id: media

            onClicked: song.visible = !song.visible
            onPlayerChanged: if (!player)
                song.visible = false
        }
    }

    Row {
        anchors.right: parent.right
        spacing: 8

        Island {
            visible: !tray.empty

            Tray {
                id: tray

                onMenuRequested: (item, x) => {
                    trayMenu.centerX = x + Theme.spacingEdge;
                    menu.item = item;
                    trayMenu.visible = true;
                }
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
        pointsAt: Theme.spacingEdge + status.parent.x + status.x + status.width / 2
    }

    Overlay {
        id: calendar

        screen: bar.screen
        offset: Theme.spacingBarTop + bar.implicitHeight + 8
        centerX: Theme.spacingEdge + centre.x + clock.parent.x + clock.x + clock.width / 2
        onVisibleChanged: if (visible)
            month.offset = 0

        Calendar {
            id: month
        }
    }

    Overlay {
        id: trayMenu

        screen: bar.screen
        offset: Theme.spacingBarTop + bar.implicitHeight + 8

        TrayMenu {
            id: menu

            open: trayMenu.visible
            onDone: trayMenu.visible = false
        }
    }

    Overlay {
        id: song

        screen: bar.screen
        offset: Theme.spacingBarTop + bar.implicitHeight + 8
        centerX: Theme.spacingEdge + centre.x + media.parent.x + media.x + media.blockCenter

        SongCard {
            player: media.player
            active: song.visible
        }
    }

    Overlay {
        id: launcher

        screen: bar.screen
        offset: Theme.spacingBarTop + bar.implicitHeight + 8

        Launcher {
            open: launcher.visible
            onDone: launcher.visible = false
        }
    }
}
