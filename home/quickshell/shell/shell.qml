import QtQuick
import Quickshell

ShellRoot {
    Osd {}

    Variants {
        model: Quickshell.screens

        Bar {}
    }
}
