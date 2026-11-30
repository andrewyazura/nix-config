pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Module {
    id: power

    function run(command: list<string>): void {
        menu.visible = false;
        Quickshell.execDetached(command);
    }

    onClicked: menu.visible = !menu.visible

    Icon {
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.subtle
        text: "󰐥"
    }

    PopupWindow {
        id: menu

        anchor.item: power
        anchor.edges: Edges.Bottom | Edges.Right
        anchor.gravity: Edges.Bottom | Edges.Left
        anchor.margins.bottom: -4
        anchor.adjustment: PopupAdjustment.Slide
        grabFocus: true
        implicitWidth: frame.implicitWidth
        implicitHeight: frame.implicitHeight
        color: "transparent"

        Rectangle {
            id: frame

            implicitWidth: 160
            implicitHeight: items.implicitHeight + 8
            color: Theme.bg
            radius: Theme.radiusPopup
            border.width: Theme.borderPanel
            border.color: Theme.overlay

            Column {
                id: items

                anchors.fill: parent
                anchors.margins: 4

                MenuItem {
                    label: "Lock"
                    command: ["loginctl", "lock-session"]
                    onChosen: power.run(command)
                }

                MenuItem {
                    label: "Suspend"
                    command: ["systemctl", "suspend"]
                    onChosen: power.run(command)
                }

                Item {
                    width: parent.width
                    height: 12
                }

                MenuItem {
                    label: "Reboot"
                    command: ["systemctl", "reboot"]
                    onChosen: power.run(command)
                }

                MenuItem {
                    label: "Shut down"
                    command: ["systemctl", "poweroff"]
                    onChosen: power.run(command)
                }
            }
        }
    }

    component MenuItem: Rectangle {
        id: item

        required property string label
        required property list<string> command

        signal chosen

        width: parent.width
        height: text.implicitHeight + 8
        radius: Theme.radiusItem
        color: mouse.containsMouse ? Theme.overlay : "transparent"

        Label {
            id: text

            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 12
            color: mouse.containsMouse ? Theme.bright : Theme.text
            text: item.label
        }

        MouseArea {
            id: mouse

            anchors.fill: parent
            hoverEnabled: true
            onClicked: item.chosen()
        }
    }
}
