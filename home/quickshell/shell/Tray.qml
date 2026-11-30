pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Widgets

Row {
    id: tray

    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property bool muted: source?.audio?.muted ?? false
    readonly property bool empty: SystemTray.items.values.length === 0 && !muted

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

            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: 18
            implicitHeight: 18

            IconImage {
                anchors.fill: parent
                source: item.modelData.icon
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                onClicked: event => {
                    if (event.button === Qt.LeftButton && !item.modelData.onlyMenu) {
                        item.modelData.activate();
                    } else if (event.button === Qt.MiddleButton) {
                        item.modelData.secondaryActivate();
                    } else if (item.modelData.hasMenu) {
                        const window = item.QsWindow.window;
                        const point = item.mapToItem(window.contentItem, 0, item.height + 12);
                        item.modelData.display(window, point.x, point.y);
                    }
                }
                onWheel: event => item.modelData.scroll(event.angleDelta.y, false)
            }
        }
    }

    Icon {
        anchors.verticalCenter: parent.verticalCenter
        visible: tray.muted
        color: Theme.red
        text: "mic_off"

        MouseArea {
            anchors.fill: parent
            onClicked: tray.source.audio.muted = !tray.muted
        }
    }
}
