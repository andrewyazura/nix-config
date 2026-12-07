pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

ShellRoot {
    Wallpaper {}

    Osd {
        suppressed: bars.instances.some(bar => bar.overlayOpen)
    }

    Screenshot {}

    Overview {}

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            const open = bars.instances.find(bar => bar.launcherOpen);
            if (open)
                open.launcherOpen = false;
            else
                (bars.instances.find(bar => bar.screen.name === Hyprland.focusedMonitor?.name) ?? bars.instances[0]).launcherOpen = true;
        }
    }

    Variants {
        id: bars

        model: Quickshell.screens

        Bar {
            id: bar

            onOverlayOpenChanged: if (overlayOpen)
                bars.instances.filter(other => other !== bar).forEach(other => other.closePopups())
        }
    }
}
