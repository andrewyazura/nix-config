pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.SystemTray

Rectangle {
    id: popup

    property SystemTrayItem item: null
    property bool open: false
    property var stack: []
    readonly property QsMenuOpener shown: [root, first, second, third][stack.length]

    signal done

    function label(text: string): string {
        return text.replace(/__/g, "\u0000").replace(/_/g, "").replace(/\u0000/g, "_");
    }

    function choose(entry: QsMenuEntry): void {
        if (!entry.hasChildren) {
            entry.triggered();
            done();
        } else if (stack.length < 3) {
            stack = [...stack, entry];
        }
    }

    implicitWidth: 240
    implicitHeight: list.implicitHeight + 12
    color: Theme.bg
    radius: 12
    border.width: Theme.borderPanel
    border.color: Theme.overlay

    onOpenChanged: if (!open)
        stack = []

    QsMenuOpener {
        id: root

        menu: popup.open && popup.item?.hasMenu ? popup.item.menu : null
    }

    QsMenuOpener {
        id: first

        menu: popup.stack[0] ?? null
    }

    QsMenuOpener {
        id: second

        menu: popup.stack[1] ?? null
    }

    QsMenuOpener {
        id: third

        menu: popup.stack[2] ?? null
    }

    MouseArea {
        anchors.fill: parent
    }

    Column {
        id: list

        x: 6
        y: 6
        width: parent.width - 12

        Entry {
            visible: popup.stack.length > 0
            icon: "chevron_left"
            text: "Back"
            onChosen: popup.stack = popup.stack.slice(0, -1)
        }

        Repeater {
            model: popup.shown.children

            Item {
                id: row

                required property QsMenuEntry modelData

                width: list.width
                height: modelData.isSeparator ? 9 : button.height

                Rectangle {
                    anchors.centerIn: parent
                    visible: row.modelData.isSeparator
                    width: parent.width - 12
                    height: 1
                    color: Theme.raised
                }

                Entry {
                    id: button

                    visible: !row.modelData.isSeparator
                    enabled: row.modelData.enabled
                    icon: row.modelData.buttonType === QsMenuButtonType.CheckBox ? (row.modelData.checkState === Qt.Checked ? "check_box" : "check_box_outline_blank") : row.modelData.buttonType === QsMenuButtonType.RadioButton ? (row.modelData.checkState === Qt.Checked ? "radio_button_checked" : "radio_button_unchecked") : ""
                    text: popup.label(row.modelData.text)
                    more: row.modelData.hasChildren
                    onChosen: popup.choose(row.modelData)
                }
            }
        }

        Item {
            visible: popup.shown.children.values.length > 0
            width: parent.width
            height: 9

            Rectangle {
                anchors.centerIn: parent
                width: parent.width - 12
                height: 1
                color: Theme.raised
            }
        }

        Entry {
            icon: "power_settings_new"
            text: `Quit ${popup.item?.title || popup.item?.id || ""}`
            danger: true
            onChosen: {
                Quickshell.execDetached([Config.quitApp, "tray", popup.item.id]);
                popup.done();
            }
        }
    }

    component Entry: Rectangle {
        id: entry

        property string icon: ""
        property string text: ""
        property bool more: false
        property bool danger: false

        signal chosen

        width: list.width
        height: 30
        radius: 8
        color: area.containsMouse && enabled ? (danger ? Qt.tint(Theme.bg, Qt.alpha(Theme.red, 0.22)) : Theme.raised) : "transparent"

        Icon {
            anchors.left: parent.left
            anchors.leftMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            visible: entry.icon !== ""
            width: 20
            font.pixelSize: 18
            color: entry.danger ? Theme.red : Theme.subtle
            text: entry.icon
        }

        Label {
            anchors.left: parent.left
            anchors.leftMargin: entry.icon !== "" ? 34 : 12
            anchors.right: parent.right
            anchors.rightMargin: entry.more ? 30 : 12
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            color: entry.danger ? Theme.red : entry.enabled ? Theme.text : Theme.muted
            font.pixelSize: 13
            text: entry.text
        }

        Icon {
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            visible: entry.more
            color: Theme.subtle
            text: "chevron_right"
        }

        MouseArea {
            id: area

            anchors.fill: parent
            hoverEnabled: true
            onClicked: entry.chosen()
        }
    }
}
