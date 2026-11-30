import QtQuick
import Quickshell.Hyprland
import Quickshell.Io

Module {
    id: language

    property string layout: ""

    function label(name: string): string {
        if (name.startsWith("English"))
            return "EN";
        if (name.startsWith("Ukrainian"))
            return "UA";
        return name.slice(0, 2).toUpperCase();
    }

    Icon {
        anchors.baseline: code.baseline
        text: "󰌌"
    }

    Label {
        id: code

        anchors.verticalCenter: parent.verticalCenter
        text: language.layout
    }

    Process {
        running: true
        command: ["hyprctl", "devices", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const main = JSON.parse(text).keyboards.find(k => k.main);
                    language.layout = language.label(main.active_keymap);
                } catch (error) {
                    console.warn(`hyprctl devices: ${error}`);
                }
            }
        }
    }

    Connections {
        target: Hyprland

        function onRawEvent(event: HyprlandEvent): void {
            if (event.name === "activelayout")
                language.layout = language.label(event.data.slice(event.data.indexOf(",") + 1));
        }
    }
}
