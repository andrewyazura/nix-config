pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Widgets

Rectangle {
    id: launcher

    property bool open: false
    property int selected: 0
    readonly property string query: input.text.trim()
    readonly property var results: rank(query.toLowerCase())

    signal done

    function uses(entry: DesktopEntry): int {
        return launches.counts[entry.id] ?? 0;
    }

    function tier(entry: DesktopEntry, query: string): int {
        const name = entry.name.toLowerCase();
        if (name.startsWith(query))
            return 0;
        if (name.split(/[\s:._-]+/).some(word => word.startsWith(query)))
            return 1;
        if (name.includes(query))
            return 2;
        if ((entry.genericName || entry.comment).toLowerCase().includes(query))
            return 3;
        return -1;
    }

    function rank(query: string): var {
        const byUse = (a, b) => uses(b) - uses(a) || a.name.localeCompare(b.name);
        const entries = DesktopEntries.applications.values.filter(entry => !entry.noDisplay);
        if (query === "")
            return entries.sort(byUse).slice(0, 8);
        return entries.map(entry => ({
                    entry,
                    tier: tier(entry, query)
                })).filter(match => match.tier >= 0).sort((a, b) => a.tier - b.tier || byUse(a.entry, b.entry)).slice(0, 8).map(match => match.entry);
    }

    function highlight(name: string): string {
        const escape = text => text.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
        const start = query === "" ? -1 : name.toLowerCase().indexOf(query.toLowerCase());
        if (start < 0)
            return escape(name);
        const end = start + query.length;
        return `${escape(name.slice(0, start))}<font color="${Theme.accent}"><b>${escape(name.slice(start, end))}</b></font>${escape(name.slice(end))}`;
    }

    function launch(entry: DesktopEntry): void {
        const quote = text => `'${text.replace(/'/g, "'\\''")}'`;
        const command = [...(entry.runInTerminal ? ["ghostty", "-e"] : []), ...Array.from(entry.command)].map(quote).join(" ");
        const line = entry.workingDirectory ? `cd ${quote(entry.workingDirectory)} && ${command}` : command;
        Hyprland.dispatch(`hl.dsp.exec_cmd("${line.replace(/\\/g, "\\\\").replace(/"/g, "\\\"")}")`);
        launches.counts = Object.assign({}, launches.counts, {
            [entry.id]: uses(entry) + 1
        });
        history.writeAdapter();
        done();
    }

    implicitWidth: 360
    implicitHeight: column.implicitHeight + 16
    color: Theme.bg
    radius: 18
    border.width: Theme.borderPanel
    border.color: Theme.overlay

    onOpenChanged: {
        input.text = "";
        if (open)
            input.forceActiveFocus();
    }

    FileView {
        id: history

        path: Config.launcherHistory

        JsonAdapter {
            id: launches

            property var counts: ({})
        }
    }

    MouseArea {
        anchors.fill: parent
    }

    Column {
        id: column

        x: 8
        y: 8
        width: parent.width - 16
        spacing: 6

        Rectangle {
            width: parent.width
            height: 38
            radius: 12
            color: Theme.sunken
            border.width: 1
            border.color: Theme.raised

            Icon {
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                text: "search"
            }

            Label {
                anchors.fill: input
                visible: input.text === ""
                verticalAlignment: Text.AlignVCenter
                color: Theme.muted
                font.pixelSize: 14
                text: "Search apps"
            }

            TextInput {
                id: input

                anchors.left: parent.left
                anchors.leftMargin: 40
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                clip: true
                color: Theme.bright
                selectionColor: Theme.overlay
                selectedTextColor: Theme.bright
                font.family: Theme.fontMono
                font.pixelSize: 14
                renderType: Text.NativeRendering
                onTextChanged: launcher.selected = 0
                onAccepted: if (launcher.results.length > 0)
                    launcher.launch(launcher.results[launcher.selected])
                Keys.onUpPressed: launcher.selected = Math.max(0, launcher.selected - 1)
                Keys.onDownPressed: launcher.selected = Math.min(launcher.results.length - 1, launcher.selected + 1)
            }
        }

        Label {
            visible: launcher.results.length === 0 && launcher.query !== ""
            leftPadding: 10
            topPadding: 4
            bottomPadding: 4
            color: Theme.muted
            font.pixelSize: 13
            text: `No app matches “${launcher.query}”`
        }

        Repeater {
            model: launcher.results

            Rectangle {
                id: row

                required property DesktopEntry modelData
                required property int index

                width: column.width
                height: 34
                radius: 9
                color: launcher.selected === index ? Theme.raised : "transparent"

                IconImage {
                    id: icon

                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    implicitSize: 22
                    visible: source != ""
                    source: Quickshell.iconPath(row.modelData.icon, true)
                }

                Rectangle {
                    anchors.fill: icon
                    visible: !icon.visible
                    radius: 5
                    color: Theme.raised

                    Icon {
                        anchors.centerIn: parent
                        color: Theme.subtle
                        font.pixelSize: 16
                        text: "apps"
                    }
                }

                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: 42
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    textFormat: Text.StyledText
                    color: launcher.selected === row.index ? Theme.bright : Theme.text
                    font.pixelSize: 14
                    text: launcher.highlight(row.modelData.name)
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: launcher.selected = row.index
                    onClicked: launcher.launch(row.modelData)
                }
            }
        }
    }
}
