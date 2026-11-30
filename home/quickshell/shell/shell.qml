import QtQuick
import Quickshell

ShellRoot {
    Osd {}

    Screenshot {}

    Overview {}

    Variants {
        model: Quickshell.screens

        Bar {}
    }
}
