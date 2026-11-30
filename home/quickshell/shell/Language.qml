pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

Singleton {
    id: language

    property string layout: ""
    property list<string> layouts: []

    function label(name: string): string {
        if (name.startsWith("English"))
            return "EN";
        if (name.startsWith("Ukrainian"))
            return "UA";
        return name.slice(0, 2).toUpperCase();
    }

    function switchTo(index: int): void {
        Quickshell.execDetached(["hyprctl", "switchxkblayout", "all", String(index)]);
    }

    Process {
        running: true
        command: ["hyprctl", "devices", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const main = JSON.parse(text).keyboards.find(k => k.main);
                    language.layout = language.label(main.active_keymap);
                    language.layouts = main.layout.split(",").map(code => code === "us" ? "EN" : code.toUpperCase());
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
