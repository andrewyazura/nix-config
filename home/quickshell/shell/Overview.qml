pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets

Scope {
    id: overview

    property bool active: false
    property string pending: ""
    property int closing: 0

    function choose(address: string): void {
        pending = address;
        closing = Quickshell.screens.length;
        active = false;
        fallback.restart();
    }

    function focusPending(): void {
        if (pending === "")
            return;
        Hyprland.dispatch(`hl.dsp.focus({ window = "address:${pending}" })`);
        pending = "";
        fallback.stop();
    }

    Timer {
        id: fallback

        interval: 300
        onTriggered: overview.focusPending()
    }

    Connections {
        target: Hyprland

        function onRawEvent(event: HyprlandEvent): void {
            if (event.name === "closelayer" && event.data === "quickshell:overview" && --overview.closing <= 0)
                overview.focusPending();
        }
    }

    IpcHandler {
        target: "overview"

        function toggle(): void {
            if (!overview.active)
                Hyprland.refreshToplevels();
            overview.active = !overview.active;
        }
    }

    LazyLoader {
        active: overview.active

        Variants {
            model: Quickshell.screens

            PanelWindow {
                id: panel

                required property ShellScreen modelData
                readonly property HyprlandMonitor monitor: Hyprland.monitorFor(modelData)
                readonly property real gap: Theme.spacingGutter
                readonly property real margin: 4 * Theme.spacingGutter

                readonly property var columns: {
                    const workspace = monitor?.activeWorkspace?.id;
                    const windows = Hyprland.toplevels.values.filter(t => {
                        const w = t.lastIpcObject;
                        return w?.workspace?.id === workspace && w.mapped && !w.hidden;
                    }).sort((a, b) => (a.lastIpcObject.at[0] - b.lastIpcObject.at[0]) || (a.lastIpcObject.at[1] - b.lastIpcObject.at[1]));
                    const result = [];
                    for (const t of windows) {
                        const last = result[result.length - 1];
                        if (last && last[0].lastIpcObject.at[0] === t.lastIpcObject.at[0])
                            last.push(t);
                        else
                            result.push([t]);
                    }
                    return result;
                }

                readonly property real factor: {
                    if (columns.length === 0)
                        return 1;
                    const widths = columns.map(c => Math.max(...c.map(t => t.lastIpcObject.size[0])));
                    let factor = (width - 2 * margin - gap * (columns.length - 1)) / widths.reduce((a, b) => a + b, 0);
                    for (const c of columns) {
                        const height = c.reduce((sum, t) => sum + t.lastIpcObject.size[1], 0);
                        factor = Math.min(factor, (0.6 * panel.height - gap * (c.length - 1)) / height);
                    }
                    return factor;
                }

                screen: modelData
                anchors {
                    top: true
                    bottom: true
                    left: true
                    right: true
                }
                exclusionMode: ExclusionMode.Ignore
                color: Qt.rgba(0, 0, 0, 0.6)
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
                WlrLayershell.namespace: "quickshell:overview"

                Item {
                    anchors.fill: parent
                    focus: true
                    Keys.onEscapePressed: overview.active = false
                }

                Row {
                    anchors.centerIn: parent
                    spacing: panel.gap

                    Repeater {
                        model: panel.columns

                        Column {
                            required property var modelData

                            anchors.verticalCenter: parent?.verticalCenter
                            spacing: panel.gap

                            Repeater {
                                model: parent.modelData

                                Thumbnail {
                                    factor: panel.factor
                                    onChosen: address => overview.choose(address)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    component Thumbnail: ClippingRectangle {
        id: thumbnail

        required property HyprlandToplevel modelData
        required property real factor
        readonly property var window: modelData.lastIpcObject
        readonly property DesktopEntry entry: DesktopEntries.heuristicLookup(window.class)

        signal chosen(string address)

        width: window.size[0] * factor
        height: window.size[1] * factor
        radius: Theme.radiusWindow
        color: Theme.surface
        border.width: Theme.borderWindow
        border.color: modelData.activated ? Theme.accent : mouse.containsMouse ? Theme.subtle : Theme.overlay

        ScreencopyView {
            id: view

            anchors.fill: parent
            captureSource: thumbnail.modelData.wayland
            live: true
        }

        Column {
            anchors.centerIn: parent
            width: parent.width - 2 * Theme.spacingGutter
            visible: !view.hasContent
            spacing: Theme.spacingGutter

            IconImage {
                anchors.horizontalCenter: parent.horizontalCenter
                implicitSize: Math.min(64, thumbnail.height / 3)
                source: Quickshell.iconPath(thumbnail.entry?.icon ?? thumbnail.window.class, "application-x-executable")
            }

            Label {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                color: Theme.text
                text: thumbnail.window.title
            }
        }

        MouseArea {
            id: mouse

            anchors.fill: parent
            hoverEnabled: true
            onClicked: thumbnail.chosen(thumbnail.window.address)
        }
    }
}
