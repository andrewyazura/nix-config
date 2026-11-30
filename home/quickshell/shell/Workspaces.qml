pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland

Row {
    id: workspaces

    required property ShellScreen screen
    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)

    Repeater {
        model: ScriptModel {
            values: Hyprland.workspaces.values.filter(w => w.id > 0 && w.monitor === workspaces.monitor).sort((a, b) => a.id - b.id)
        }

        Item {
            id: slot

            required property HyprlandWorkspace modelData

            implicitWidth: dot.width + 8
            implicitHeight: 32

            Rectangle {
                id: dot

                anchors.centerIn: parent
                width: slot.modelData.active ? 24 : 8
                height: 8
                radius: 4
                color: slot.modelData.urgent ? Theme.red : mouse.containsMouse ? Theme.subtle : Theme.muted
                gradient: slot.modelData.active && !slot.modelData.urgent ? active : null
            }

            Gradient {
                id: active

                orientation: Gradient.Horizontal

                GradientStop {
                    position: 0
                    color: Theme.accent
                }
                GradientStop {
                    position: 1
                    color: Theme.accentAlt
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
