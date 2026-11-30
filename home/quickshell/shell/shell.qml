import QtQuick
import Quickshell

ShellRoot {
    Osd {}

    Screenshot {}

    Variants {
        model: Quickshell.screens

        Bar {}
    }
}
