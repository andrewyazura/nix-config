import QtQuick
import Quickshell
import Quickshell.Wayland

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: wallpaper

        required property ShellScreen modelData

        screen: modelData
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        exclusionMode: ExclusionMode.Ignore
        color: Theme.sunken
        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.namespace: "quickshell:wallpaper"

        Image {
            anchors.fill: parent
            source: Config.wallpaper
            fillMode: Config.tileWallpaper ? Image.Tile : Image.PreserveAspectCrop
            sourceSize: Config.tileWallpaper ? undefined : Qt.size(wallpaper.width * wallpaper.devicePixelRatio, wallpaper.height * wallpaper.devicePixelRatio)
        }
    }
}
