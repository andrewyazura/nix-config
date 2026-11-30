pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland

Scope {
    id: screenshot

    property bool active: false
    readonly property string path: `${Quickshell.env("XDG_RUNTIME_DIR")}/quickshell-screenshot.png`

    function copy(): void {
        Quickshell.execDetached(["sh", "-c", 'wl-copy --type image/png < "$1"; rm -f "$1"', "sh", path]);
    }

    IpcHandler {
        target: "screenshot"

        function region(): void {
            if (screenshot.active)
                return;
            Hyprland.refreshToplevels();
            screenshot.active = true;
        }
    }

    LazyLoader {
        active: screenshot.active

        Variants {
            model: Quickshell.screens

            PanelWindow {
                id: overlay

                required property ShellScreen modelData
                readonly property HyprlandMonitor monitor: Hyprland.monitorFor(modelData)
                readonly property real ratio: frame.sourceSize.width / width
                property rect selection: Qt.rect(0, 0, 0, 0)
                property bool busy: false

                readonly property var windows: Hyprland.toplevels.values.map(t => t.lastIpcObject).filter(w => w.mapped && !w.hidden && w.monitor === monitor?.id && w.workspace?.id === monitor?.activeWorkspace?.id).sort((a, b) => (b.floating - a.floating) || (a.focusHistoryID - b.focusHistoryID))

                function windowAt(x: real, y: real): rect {
                    const gx = x + monitor.x;
                    const gy = y + monitor.y;
                    const w = windows.find(w => gx >= w.at[0] && gx < w.at[0] + w.size[0] && gy >= w.at[1] && gy < w.at[1] + w.size[1]);
                    if (!w)
                        return Qt.rect(0, 0, 0, 0);
                    const left = Math.max(0, w.at[0] - monitor.x);
                    const top = Math.max(0, w.at[1] - monitor.y);
                    const right = Math.min(width, w.at[0] + w.size[0] - monitor.x);
                    const bottom = Math.min(height, w.at[1] + w.size[1] - monitor.y);
                    return Qt.rect(left, top, right - left, bottom - top);
                }

                function capture(area: rect): void {
                    if (area.width < 1 || area.height < 1 || busy)
                        return;
                    busy = true;
                    selection = area;
                    crop.width = Math.floor(area.width * ratio) / ratio;
                    crop.height = Math.floor(area.height * ratio) / ratio;
                    const started = crop.grabToImage(result => {
                        if (result.saveToFile(screenshot.path))
                            screenshot.copy();
                        screenshot.active = false;
                    });
                    if (!started)
                        screenshot.active = false;
                }

                screen: modelData
                anchors {
                    top: true
                    bottom: true
                    left: true
                    right: true
                }
                exclusionMode: ExclusionMode.Ignore
                color: "transparent"
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
                WlrLayershell.namespace: "quickshell:screenshot"

                ShaderEffect {
                    id: crop

                    readonly property point origin: Qt.point(overlay.selection.x * overlay.ratio, overlay.selection.y * overlay.ratio)
                    readonly property size pixels: Qt.size(width * overlay.ratio, height * overlay.ratio)
                    readonly property size sourceSize: frame.sourceSize
                    readonly property ShaderEffectSource source: ShaderEffectSource {
                        sourceItem: frame
                        textureSize: frame.sourceSize
                        smooth: false
                    }

                    fragmentShader: Qt.resolvedUrl("crop.frag.qsb")
                }

                ScreencopyView {
                    id: frame

                    anchors.fill: parent
                    captureSource: overlay.modelData
                }

                Item {
                    readonly property color shade: Qt.rgba(0, 0, 0, 0.45)

                    anchors.fill: parent
                    visible: frame.hasContent

                    Rectangle {
                        width: parent.width
                        height: shown.y
                        color: parent.shade
                    }

                    Rectangle {
                        y: shown.y + shown.height
                        width: parent.width
                        height: parent.height - y
                        color: parent.shade
                    }

                    Rectangle {
                        y: shown.y
                        width: shown.x
                        height: shown.height
                        color: parent.shade
                    }

                    Rectangle {
                        x: shown.x + shown.width
                        y: shown.y
                        width: parent.width - x
                        height: shown.height
                        color: parent.shade
                    }

                    Rectangle {
                        id: shown

                        readonly property rect area: mouse.dragging ? overlay.selection : mouse.hovered

                        x: area.x
                        y: area.y
                        width: area.width
                        height: area.height
                        color: "transparent"
                        border.width: 2
                        border.color: Theme.accent
                        visible: width > 0 && height > 0
                    }
                }

                MouseArea {
                    id: mouse

                    property point start
                    property bool dragging: false
                    property rect hovered: Qt.rect(0, 0, 0, 0)

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.CrossCursor
                    focus: true
                    onPressed: event => {
                        start = Qt.point(Math.round(event.x), Math.round(event.y));
                        dragging = false;
                    }
                    onPositionChanged: event => {
                        const x = Math.round(event.x);
                        const y = Math.round(event.y);
                        if (!pressed) {
                            hovered = overlay.windowAt(event.x, event.y);
                            return;
                        }
                        if (!dragging && Math.abs(x - start.x) + Math.abs(y - start.y) > 3)
                            dragging = true;
                        if (dragging)
                            overlay.selection = Qt.rect(Math.min(start.x, x), Math.min(start.y, y), Math.abs(x - start.x), Math.abs(y - start.y));
                    }
                    onReleased: event => overlay.capture(dragging ? overlay.selection : overlay.windowAt(event.x, event.y))
                    Keys.onEscapePressed: screenshot.active = false
                }
            }
        }
    }
}
