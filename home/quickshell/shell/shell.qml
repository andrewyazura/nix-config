import QtQuick
import Quickshell

ShellRoot {
    Wallpaper {}

    Osd {
        suppressed: bars.instances.some(bar => bar.overlayOpen)
    }

    Screenshot {}

    Overview {}

    Variants {
        id: bars

        model: Quickshell.screens

        Bar {}
    }
}
