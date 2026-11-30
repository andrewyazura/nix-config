import QtQuick
import Quickshell.Services.Pipewire

Rectangle {
    id: status

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property int percent: Math.round((sink?.audio?.volume ?? 0) * 100)
    property bool open: false

    signal clicked

    implicitWidth: row.implicitWidth + 28
    implicitHeight: 34
    radius: height / 2
    color: Theme.bg
    border.width: Theme.borderPanel
    border.color: Theme.accent

    PwObjectTracker {
        objects: [status.sink]
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: 12

        Label {
            anchors.verticalCenter: parent.verticalCenter
            visible: text !== ""
            color: Theme.text
            font.pixelSize: Theme.fontSizeBar - 1
            font.weight: Font.DemiBold
            text: Language.layout
        }

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            filled: true
            color: Network.connected ? Theme.text : Theme.red
            text: !Network.connected ? "wifi_off" : Network.wifi ? "wifi" : "lan"
        }

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            filled: !status.muted
            color: status.muted ? Theme.muted : Theme.text
            text: status.muted ? "volume_off" : "volume_up"
        }

        Loader {
            anchors.verticalCenter: parent.verticalCenter
            active: Config.battery
            sourceComponent: Battery {}
        }

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.muted
            text: status.open ? "expand_less" : "expand_more"
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: status.clicked()
        onWheel: event => {
            if (!status.sink?.audio)
                return;
            if (event.angleDelta.y > 0 && status.percent < 100)
                status.sink.audio.volume = (status.percent + 1) / 100;
            else if (event.angleDelta.y < 0 && status.percent > 0)
                status.sink.audio.volume = (status.percent - 1) / 100;
        }
    }
}
