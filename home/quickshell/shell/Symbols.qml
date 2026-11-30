pragma Singleton

import QtQuick
import Quickshell

Singleton {
    readonly property string family: loader.name

    FontLoader {
        id: loader

        source: `file://${Config.symbols}`
    }
}
