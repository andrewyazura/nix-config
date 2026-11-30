import QtQuick
import Quickshell

ShellRoot {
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
