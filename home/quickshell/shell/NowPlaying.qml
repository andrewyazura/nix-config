pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Services.Mpris

Row {
    id: media

    readonly property MprisPlayer player: {
        const players = Mpris.players.values.filter(p => p.dbusName !== "org.mpris.MediaPlayer2.playerctld" && p.playbackState !== MprisPlaybackState.Stopped);
        return players.find(p => p.isPlaying) ?? players[0] ?? null;
    }
    readonly property bool playing: player?.isPlaying ?? false
    readonly property real blockCenter: block.x + block.width / 2
    readonly property Item target: block

    signal clicked

    anchors.verticalCenter: parent?.verticalCenter
    visible: player !== null
    spacing: 14

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 1
        height: 16
        color: Theme.overlay
    }

    Item {
        id: block

        anchors.verticalCenter: parent.verticalCenter
        implicitWidth: track.implicitWidth
        implicitHeight: 34

        Row {
            id: track

            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            Row {
                id: bars

                property var levels: [0.5, 1, 0.67]

                anchors.verticalCenter: parent.verticalCenter
                height: 12
                spacing: 2

                Timer {
                    interval: 160
                    running: media.playing
                    repeat: true
                    onTriggered: bars.levels = bars.levels.map(() => 0.35 + 0.65 * Math.random())
                }

                Repeater {
                    model: 3

                    Rectangle {
                        required property int index

                        anchors.bottom: parent.bottom
                        width: 3
                        height: Math.round(12 * (media.playing ? bars.levels[index] : 0.35))
                        radius: 1
                        color: media.playing ? Theme.purple : Theme.muted
                    }
                }
            }

            Label {
                id: title

                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, 260)
                elide: Text.ElideRight
                color: Theme.text
                text: media.player?.trackTitle ?? ""
            }

            Label {
                anchors.baseline: title.baseline
                visible: text !== ""
                width: Math.min(implicitWidth, 160)
                elide: Text.ElideRight
                font.pixelSize: Theme.fontSizeBar - 2
                color: Theme.muted
                text: media.player?.trackArtist ?? ""
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: media.clicked()
        }
    }
}
