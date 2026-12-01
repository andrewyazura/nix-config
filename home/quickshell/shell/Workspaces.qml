pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland

Row {
    id: workspaces

    required property ShellScreen screen
    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)
    readonly property var symbols: ({
            "Spotify": "music_note",
            "anki": "cards_stack",
            "antigravity": "robot",
            "com.anthropic.Claude": "robot",
            "com.mitchellh.ghostty": "terminal",
            "cs2": "sports_esports",
            "google-chrome": "globe",
            "org.prismlauncher.PrismLauncher": "sports_esports",
            "org.qbittorrent.qBittorrent": "skull",
            "org.telegram.desktop": "chat",
            "signal": "chat",
            "spotifast": "music_note",
            "steam": "sports_esports",
            "vesktop": "headset_mic"
        })

    spacing: 4

    Component.onCompleted: Hyprland.refreshToplevels()

    Timer {
        id: refresh

        interval: 100
        onTriggered: Hyprland.refreshToplevels()
    }

    Connections {
        target: Hyprland

        function onRawEvent(event: HyprlandEvent): void {
            if (["openwindow", "closewindow", "movewindow"].includes(event.name))
                refresh.restart();
        }
    }

    Repeater {
        model: ScriptModel {
            values: Hyprland.workspaces.values.filter(w => w.id > 0 && w.monitor === workspaces.monitor).sort((a, b) => a.id - b.id)
        }

        Rectangle {
            id: slot

            required property HyprlandWorkspace modelData
            readonly property var windows: modelData.toplevels.values.filter(t => {
                const w = t.lastIpcObject;
                return w?.mapped !== false && !w?.hidden;
            }).sort((a, b) => (a.lastIpcObject?.at?.[0] ?? 0) - (b.lastIpcObject?.at?.[0] ?? 0))

            anchors.verticalCenter: parent?.verticalCenter
            implicitWidth: icons.implicitWidth + 14
            implicitHeight: 24
            radius: 8
            color: modelData.active ? Theme.raised : "transparent"

            Row {
                id: icons

                anchors.centerIn: parent
                spacing: 3

                Repeater {
                    model: slot.windows.length > 0 ? slot.windows.map(t => workspaces.symbols[t.lastIpcObject?.class ?? t.wayland?.appId] ?? "web_asset") : ["crop_square"]

                    Icon {
                        required property string modelData

                        color: slot.modelData.urgent ? Theme.red : slot.modelData.active ? Theme.accent : mouse.containsMouse ? Theme.text : Theme.subtle
                        font.pixelSize: 16
                        text: modelData
                    }
                }
            }

            MouseArea {
                id: mouse

                anchors.fill: parent
                hoverEnabled: true
                onClicked: slot.modelData.activate()
            }
        }
    }
}
