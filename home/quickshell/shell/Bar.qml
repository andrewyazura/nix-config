import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: bar

    required property ShellScreen modelData
    readonly property bool overlayOpen: panel.visible || calendar.visible || song.visible || trayMenu.visible || launcher.visible
    property alias launcherOpen: launcher.visible

    function closePopups(): void {
        for (const popup of [panel, calendar, trayMenu, song, launcher])
            popup.visible = false;
    }

    function clickBehind(popup: var, x: real, y: real, button: int): void {
        const within = block => block.mapFromItem(null, x - Theme.spacingEdge, y - Theme.spacingBarTop);
        const icon = tray.iconAt(within(tray));
        if (icon) {
            const shown = popup === trayMenu ? menu.item : null;
            popup.visible = false;
            icon.click(button);
            if (shown && menu.item === shown)
                trayMenu.visible = false;
        } else if (button === Qt.LeftButton) {
            const popups = [[clock, calendar], [media.target, song], [status, panel]];
            const hit = popups.find(([block]) => block.visible && block.contains(within(block)));
            if (hit && hit[1] !== popup)
                hit[1].visible = true;
        }
    }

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
        onClickedOutside: (x, y, button) => bar.clickBehind(panel, x, y, button)
    }

    Overlay {
        id: calendar

        screen: bar.screen
        offset: Theme.spacingBarTop + bar.implicitHeight + 8
        centerX: Theme.spacingEdge + centre.x + clock.parent.x + clock.x + clock.width / 2
        onClickedOutside: (x, y, button) => bar.clickBehind(calendar, x, y, button)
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
        onClickedOutside: (x, y, button) => bar.clickBehind(trayMenu, x, y, button)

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
        onClickedOutside: (x, y, button) => bar.clickBehind(song, x, y, button)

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
