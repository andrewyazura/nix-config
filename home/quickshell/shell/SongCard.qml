pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Services.Mpris
import Quickshell.Widgets

Rectangle {
    id: card

    required property MprisPlayer player
    property bool active: false
    property real seeking: -1
    readonly property bool live: (player?.length ?? 0) >= 9223372036854
    readonly property real length: live ? 0 : player?.length ?? 0
    readonly property bool seekable: (player?.canSeek ?? false) && length > 0
    readonly property real fraction: seeking >= 0 ? seeking : length > 0 ? Math.min(1, (player?.position ?? 0) / length) : 0

    function time(seconds: real): string {
        const total = Math.max(0, Math.floor(seconds));
        return `${Math.floor(total / 60)}:${String(total % 60).padStart(2, "0")}`;
    }

    implicitWidth: 340
    implicitHeight: content.implicitHeight + 28
    color: Theme.bg
    radius: 18
    border.width: Theme.borderPanel
    border.color: Theme.overlay

    Timer {
        interval: 1000
        running: card.active && (card.player?.isPlaying ?? false)
        repeat: true
        onTriggered: card.player.positionChanged()
    }

    MouseArea {
        anchors.fill: parent
    }

    Row {
        id: source

        anchors.top: parent.top
        anchors.topMargin: 14
        anchors.right: parent.right
        anchors.rightMargin: 14
        spacing: 4

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.muted
            font.pixelSize: 14
            text: "headphones"
        }

        Label {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, 90)
            elide: Text.ElideRight
            color: Theme.muted
            font.pixelSize: 11
            text: card.player?.identity ?? ""
        }
    }

    Column {
        id: content

        x: 14
        y: 14
        width: parent.width - 28
        spacing: 12

        Row {
            width: parent.width
            spacing: 12

            ClippingRectangle {
                width: 72
                height: 72
                radius: 10
                color: Theme.raised

                Image {
                    id: cover

                    anchors.fill: parent
                    source: card.player ? card.player.trackArtUrl : ""
                    sourceSize: Qt.size(144, 144)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }

                Icon {
                    anchors.centerIn: parent
                    visible: cover.status !== Image.Ready
                    color: Theme.subtle
                    font.pixelSize: 32
                    text: "music_note"
                }
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 84
                spacing: 2

                Label {
                    width: parent.width
                    rightPadding: source.width + 8
                    elide: Text.ElideRight
                    color: Theme.bright
                    font.weight: Font.DemiBold
                    text: card.player?.trackTitle ?? ""
                }

                Repeater {
                    model: [[card.player?.trackArtist ?? "", Theme.subtle, 13], [card.player?.trackAlbum ?? "", Theme.muted, 12]].filter(line => line[0] !== "")

                    Label {
                        required property var modelData

                        width: parent.width
                        elide: Text.ElideRight
                        color: modelData[1]
                        font.pixelSize: modelData[2]
                        text: modelData[0]
                    }
                }
            }
        }

        Column {
            width: parent.width
            spacing: 4

            Item {
                width: parent.width
                height: 12

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 6
                    radius: 3
                    color: Theme.overlay

                    Rectangle {
                        width: parent.width * card.fraction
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

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: card.seekable
                    x: parent.width * card.fraction - width / 2
                    width: 12
                    height: 12
                    radius: 6
                    color: Theme.bright
                }

                MouseArea {
                    function move(x: real): void {
                        card.seeking = Math.min(1, Math.max(0, x / width));
                    }

                    anchors.fill: parent
                    anchors.margins: -6
                    enabled: card.seekable
                    onPressed: event => move(event.x)
                    onPositionChanged: event => move(event.x)
                    onReleased: {
                        card.player.position = card.seeking * card.length;
                        card.seeking = -1;
                    }
                }
            }

            Item {
                width: parent.width
                height: elapsed.implicitHeight
                visible: card.length > 0 || card.live

                Label {
                    id: elapsed

                    color: Theme.muted
                    font.pixelSize: 11
                    text: card.time(card.live ? card.player.position : card.fraction * card.length)
                }

                Label {
                    anchors.right: parent.right
                    color: card.live ? Theme.red : Theme.muted
                    font.pixelSize: 11
                    text: card.live ? "LIVE" : card.time(card.length)
                }
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 18

            Control {
                icon: "skip_previous"
                enabled: card.player?.canGoPrevious ?? false
                onClicked: card.player.previous()
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 40
                height: 40
                radius: 20
                color: toggle.containsMouse ? Theme.yellow : Theme.accent

                Icon {
                    anchors.centerIn: parent
                    filled: true
                    color: Theme.sunken
                    font.pixelSize: 24
                    text: card.player?.isPlaying ? "pause" : "play_arrow"
                }

                MouseArea {
                    id: toggle

                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: card.player?.canTogglePlaying ?? false
                    onClicked: card.player.togglePlaying()
                }
            }

            Control {
                icon: "skip_next"
                enabled: card.player?.canGoNext ?? false
                onClicked: card.player.next()
            }
        }
    }

    component Control: Icon {
        id: control

        property string icon

        signal clicked

        anchors.verticalCenter: parent.verticalCenter
        filled: true
        color: !enabled ? Theme.overlay : area.containsMouse ? Theme.bright : Theme.subtle
        font.pixelSize: 22
        text: icon

        MouseArea {
            id: area

            anchors.fill: parent
            anchors.margins: -6
            hoverEnabled: true
            onClicked: control.clicked()
        }
    }
}
