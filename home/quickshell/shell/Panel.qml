pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Wayland

PanelWindow {
    id: panel

    required property real offset
    required property real pointsAt
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property bool sinkMuted: sink?.audio?.muted ?? false
    readonly property bool sourceMuted: source?.audio?.muted ?? false
    property bool dnd: false
    property real uptime: 0
    property real brightness: -1
    property real requestedBrightness: -1
    readonly property var actions: ({
            lock: ["loginctl", "lock-session"],
            bedtime: ["systemctl", "suspend"],
            restart_alt: ["systemctl", "reboot"],
            power_settings_new: ["systemctl", "poweroff"]
        })

    signal clickedOutside(real x, real y, int button)

    function run(command: list<string>): void {
        visible = false;
        Quickshell.execDetached(command);
    }

    function since(seconds: real): string {
        const minutes = Math.floor(seconds / 60);
        const hours = Math.floor(minutes / 60);
        return hours >= 24 ? `up ${Math.floor(hours / 24)} d ${hours % 24} h` : `up ${hours} h ${minutes % 60} min`;
    }

    function setBrightness(value: real): void {
        requestedBrightness = Math.round(value * 100);
        brightness = requestedBrightness / 100;
        if (!brightnessSet.running)
            brightnessSet.start(requestedBrightness);
    }

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: false
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "quickshell:panel"

    onVisibleChanged: {
        if (!visible)
            return;
        uptimeFile.reload();
        modeQuery.running = true;
        Network.refreshAddress();
        if (Config.brightness)
            brightnessQuery.running = true;
    }

    PwObjectTracker {
        objects: [panel.sink, panel.source]
    }

    SystemClock {
        id: time

        precision: SystemClock.Minutes
    }

    FileView {
        id: uptimeFile

        path: "/proc/uptime"
        onLoaded: panel.uptime = parseFloat(text())
    }

    Process {
        id: modeQuery

        command: ["makoctl", "mode"]
        stdout: StdioCollector {
            onStreamFinished: panel.dnd = text.split("\n").includes("do-not-disturb")
        }
    }

    Process {
        id: modeToggle

        command: ["makoctl", "mode", "-t", "do-not-disturb"]
        onExited: modeQuery.running = true
    }

    Process {
        id: brightnessQuery

        command: ["brightnessctl", "--machine-readable", "info"]
        stdout: StdioCollector {
            onStreamFinished: {
                const percent = parseInt(text.trim().split(",")[3]);
                if (!isNaN(percent))
                    panel.brightness = percent / 100;
            }
        }
    }

    Process {
        id: brightnessSet

        property int sent: -1

        function start(percent: int): void {
            sent = percent;
            command = ["brightnessctl", "set", `${percent}%`];
            running = true;
        }

        onExited: if (panel.requestedBrightness !== sent)
            start(panel.requestedBrightness)
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        onClicked: event => {
            if (event.button === Qt.LeftButton)
                panel.visible = false;
            panel.clickedOutside(event.x, event.y, event.button);
        }
    }

    Rectangle {
        id: frame

        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: panel.offset
        anchors.rightMargin: Theme.spacingEdge
        width: 384
        implicitHeight: content.implicitHeight + 32
        color: Theme.bg
        radius: 18
        border.width: Theme.borderPanel
        border.color: Theme.overlay
        focus: true
        Keys.onEscapePressed: panel.visible = false

        MouseArea {
            anchors.fill: parent
        }

        Column {
            id: content

            x: 16
            y: 16
            width: parent.width - 32
            spacing: 14

            Item {
                width: parent.width
                implicitHeight: clock.implicitHeight

                Column {
                    id: clock

                    spacing: 4

                    Label {
                        color: Theme.bright
                        font.pixelSize: 32
                        font.bold: true
                        text: Qt.formatTime(time.date, "HH:mm")
                    }

                    Label {
                        font.pixelSize: 13
                        text: Qt.formatDate(time.date, "dddd, d MMMM")
                    }
                }

                Column {
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom

                    Repeater {
                        model: [panel.since(panel.uptime), Network.address].filter(line => line !== "")

                        Label {
                            required property string modelData

                            anchors.right: parent?.right
                            color: Theme.muted
                            font.pixelSize: 12
                            text: modelData
                        }
                    }
                }
            }

            Slider {
                width: parent.width
                icon: panel.sinkMuted ? "volume_off" : "volume_up"
                filled: !panel.sinkMuted
                muted: panel.sinkMuted
                value: panel.sink?.audio?.volume ?? 0
                label: panel.sinkMuted ? "off" : `${Math.round(value * 100)}%`
                onMoved: value => panel.sink.audio.volume = Math.round(value * 100) / 100
                onIconClicked: panel.sink.audio.muted = !panel.sinkMuted

                Icon {
                    anchors.centerIn: parent
                    color: pwvucontrol.containsMouse ? Theme.text : Theme.muted
                    text: "tune"

                    MouseArea {
                        id: pwvucontrol

                        anchors.fill: parent
                        anchors.margins: -4
                        hoverEnabled: true
                        onClicked: panel.run(["pwvucontrol"])
                    }
                }
            }

            Slider {
                width: parent.width
                icon: panel.sourceMuted ? "mic_off" : "mic"
                filled: !panel.sourceMuted
                muted: panel.sourceMuted
                value: panel.source?.audio?.volume ?? 0
                label: panel.sourceMuted ? "off" : `${Math.round(value * 100)}%`
                onMoved: value => panel.source.audio.volume = Math.round(value * 100) / 100
                onIconClicked: panel.source.audio.muted = !panel.sourceMuted
            }

            Slider {
                width: parent.width
                visible: Config.brightness
                icon: "light_mode"
                value: Math.max(0, panel.brightness)
                label: panel.brightness < 0 ? "" : `${Math.round(panel.brightness * 100)}%`
                onMoved: value => panel.setBrightness(value)
            }

            Grid {
                width: parent.width
                columns: 2
                spacing: 8

                Tile {
                    width: (parent.width - 8) / 2
                    tone: Network.connected ? Tile.On : Tile.Alert
                    icon: !Network.connected ? "wifi_off" : Network.wifi ? "wifi" : "lan"
                    filled: Network.connected
                    title: !Network.connected ? "Offline" : Network.essid || Network.iface
                    detail: Network.connected ? `↓ ${Network.format(Network.rate)}` : Network.iface
                }

                Tile {
                    width: (parent.width - 8) / 2
                    icon: "keyboard"
                    title: "Layout"

                    Rectangle {
                        implicitWidth: layouts.implicitWidth + 4
                        implicitHeight: layouts.implicitHeight + 4
                        radius: 6
                        color: Theme.sunken

                        Row {
                            id: layouts

                            anchors.centerIn: parent

                            Repeater {
                                model: Language.layouts

                                Rectangle {
                                    id: segment

                                    required property string modelData
                                    required property int index
                                    readonly property bool active: modelData === Language.layout

                                    implicitWidth: code.implicitWidth + 16
                                    implicitHeight: code.implicitHeight + 2
                                    radius: 4
                                    color: active ? Theme.accent : "transparent"

                                    Label {
                                        id: code

                                        anchors.centerIn: parent
                                        color: segment.active ? Theme.bg : Theme.subtle
                                        font.pixelSize: 12
                                        font.bold: segment.active
                                        text: segment.modelData
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: Language.switchTo(segment.index)
                                    }
                                }
                            }
                        }
                    }
                }

                Tile {
                    width: (parent.width - 8) / 2
                    tone: panel.dnd ? Tile.On : Tile.Plain
                    clickable: true
                    icon: "do_not_disturb_on"
                    filled: panel.dnd
                    title: "Do not disturb"
                    detail: panel.dnd ? "On" : "Off"
                    onClicked: modeToggle.running = true
                }

                Loader {
                    width: (parent.width - 8) / 2
                    sourceComponent: Config.battery ? batteryTile : microphoneTile
                }
            }

            Stats {
                width: parent.width
                active: panel.visible
            }

            GitHub {
                width: parent.width
            }

            Row {
                width: parent.width
                spacing: 8

                Repeater {
                    model: Object.keys(panel.actions)

                    Rectangle {
                        id: action

                        required property string modelData
                        required property int index
                        readonly property bool last: index === 3
                        readonly property color base: last ? Qt.tint(Theme.bg, Qt.alpha(Theme.red, 0.22)) : Theme.raised

                        width: (parent.width - 24) / 4
                        height: 40
                        radius: 12
                        color: mouse.containsMouse ? Qt.lighter(base, 1.25) : base

                        Icon {
                            anchors.centerIn: parent
                            color: action.last ? Theme.red : Theme.text
                            text: action.modelData
                        }

                        MouseArea {
                            id: mouse

                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: panel.run(panel.actions[action.modelData])
                        }
                    }
                }
            }
        }
    }

    Tip {
        card: frame
        pointsAt: panel.pointsAt
    }

    Component {
        id: batteryTile

        BatteryTile {}
    }

    Component {
        id: microphoneTile

        Tile {
            tone: panel.sourceMuted ? Tile.Alert : Tile.Plain
            clickable: true
            icon: panel.sourceMuted ? "mic_off" : "mic"
            title: "Microphone"
            detail: panel.sourceMuted ? "Muted" : "On"
            onClicked: panel.source.audio.muted = !panel.sourceMuted
        }
    }
}
