import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Module {
    id: volume

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property int percent: Math.round((sink?.audio?.volume ?? 0) * 100)

    onClicked: Quickshell.execDetached(["pwvucontrol"])
    onScrolled: event => {
        if (!sink?.audio)
            return;
        if (event.angleDelta.y > 0 && percent < 100)
            sink.audio.volume = (percent + 1) / 100;
        else if (event.angleDelta.y < 0 && percent > 0)
            sink.audio.volume = (percent - 1) / 100;
    }

    PwObjectTracker {
        objects: [volume.sink]
    }

    Icon {
        anchors.baseline: level.baseline
        color: volume.muted ? Theme.muted : Theme.accent
        text: volume.muted ? "󰖁" : "󰕾"
    }

    Label {
        id: level

        anchors.verticalCenter: parent.verticalCenter
        color: volume.muted ? Theme.muted : Theme.subtle
        text: volume.muted ? "MUTED" : `${volume.percent}%`
    }
}
