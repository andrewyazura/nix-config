pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Wayland

Scope {
    id: osd

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    property bool armed: false
    property bool shown: false
    property string icon: ""
    property string label: ""
    property real level: -1

    function show(icon: string, label: string, level: real): void {
        osd.icon = icon;
        osd.label = label;
        osd.level = level;
        shown = true;
        hide.restart();
    }

    function showVolume(): void {
        const audio = sink.audio;
        const percent = Math.round(audio.volume * 100);
        show(audio.muted ? "volume_off" : "volume_up", audio.muted ? "MUTED" : `${percent}%`, audio.volume);
    }

    function showMicrophone(): void {
        const muted = source.audio.muted;
        show(muted ? "mic_off" : "mic", muted ? "Microphone off" : "Microphone on", -1);
    }

    onSinkChanged: arm.restart()
    onSourceChanged: arm.restart()

    PwObjectTracker {
        objects: [osd.sink, osd.source]
    }

    Timer {
        id: arm

        interval: 1000
        running: true
        onRunningChanged: if (running)
            osd.armed = false
        onTriggered: osd.armed = true
    }

    Timer {
        id: hide

        interval: 1500
        onTriggered: osd.shown = false
    }

    Connections {
        target: osd.sink?.audio ?? null
        enabled: osd.armed

        function onVolumeChanged(): void {
            osd.showVolume();
        }

        function onMutedChanged(): void {
            osd.showVolume();
        }
    }

    Connections {
        target: osd.source?.audio ?? null
        enabled: osd.armed

        function onMutedChanged(): void {
            osd.showMicrophone();
        }
    }

    IpcHandler {
        target: "osd"

        function brightness(): void {
            brightnessQuery.running = true;
        }
    }

    Process {
        id: brightnessQuery

        command: ["brightnessctl", "--machine-readable", "info"]
        stdout: StdioCollector {
            onStreamFinished: {
                const percent = parseInt(text.trim().split(",")[3]);
                if (!isNaN(percent))
                    osd.show("light_mode", `${percent}%`, percent / 100);
            }
        }
    }

    LazyLoader {
        active: osd.shown

        PanelWindow {
            screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
            anchors.bottom: true
            margins.bottom: 80
            exclusionMode: ExclusionMode.Ignore
            implicitWidth: 300
            implicitHeight: 48
            color: "transparent"
            mask: Region {}
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "quickshell:osd"

            Rectangle {
                anchors.fill: parent
                color: Theme.bg
                radius: Theme.radiusPopup
                border.width: Theme.borderPanel
                border.color: Theme.overlay

                Row {
                    anchors.centerIn: parent
                    spacing: 12

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        font.pixelSize: 20
                        text: osd.icon
                    }

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: osd.level >= 0
                        width: 180
                        height: 6
                        radius: 3
                        color: Theme.overlay

                        Rectangle {
                            width: parent.width * Math.min(1, Math.max(0, osd.level))
                            height: parent.height
                            radius: parent.radius
                            gradient: Gradient {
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
                        }
                    }

                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        width: osd.level >= 0 ? 52 : implicitWidth
                        horizontalAlignment: osd.level >= 0 ? Text.AlignRight : Text.AlignLeft
                        color: Theme.text
                        text: osd.label
                    }
                }
            }
        }
    }
}
