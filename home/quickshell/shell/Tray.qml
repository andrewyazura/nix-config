pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Widgets

Row {
    id: tray

    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property bool muted: source?.audio?.muted ?? false
    readonly property bool empty: SystemTray.items.values.length === 0 && !muted

    signal menuRequested(SystemTrayItem item, real x)

    function iconAt(point: point): var {
        return childAt(point.x, point.y);
    }

    anchors.verticalCenter: parent?.verticalCenter
    spacing: 9

    PwObjectTracker {
        objects: [tray.source]
    }

    Repeater {
        model: SystemTray.items

        Item {
            id: item

            required property SystemTrayItem modelData

            function openMenu(): void {
                tray.menuRequested(modelData, mapToItem(null, width / 2, 0).x);
            }

            function click(button: int, menuShown: bool): void {
                if (button === Qt.LeftButton && !modelData.onlyMenu) {
                    focusApp.menuShown = menuShown;
                    focusApp.running = true;
                } else if (button === Qt.MiddleButton) {
                    modelData.secondaryActivate();
                } else if (!menuShown) {
                    openMenu();
                }
            }

            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: 18
            implicitHeight: 18

            Process {
                id: focusApp

                property bool menuShown: false

                command: [Config.focusApp, item.modelData.id]
                onExited: code => {
                    if (code !== 0 && !menuShown)
                        item.openMenu();
                }
            }

            IconImage {
                anchors.fill: parent
                source: item.modelData.icon
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                onClicked: event => item.click(event.button, false)
                onWheel: event => item.modelData.scroll(event.angleDelta.y, false)
            }
        }
    }

    Icon {
        id: microphone

        function click(button: int): void {
            if (button === Qt.LeftButton)
                tray.source.audio.muted = !tray.muted;
        }

        anchors.verticalCenter: parent.verticalCenter
        visible: tray.muted
        color: Theme.red
        text: "mic_off"

        MouseArea {
            anchors.fill: parent
            onClicked: event => microphone.click(event.button)
        }
    }
}
