import QtQuick
import Quickshell.Services.Pipewire

Module {
    id: microphone

    readonly property PwNode source: Pipewire.defaultAudioSource

    visible: source?.audio?.muted ?? false

    PwObjectTracker {
        objects: [microphone.source]
    }

    Icon {
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.red
        text: "󰍭"
    }
}
