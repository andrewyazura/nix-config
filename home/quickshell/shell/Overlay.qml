import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: overlay

    default property alias content: holder.data
    required property real offset

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: false
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "quickshell:overlay"

    MouseArea {
        anchors.fill: parent
        onClicked: overlay.visible = false
    }

    Item {
        id: holder

        anchors.top: parent.top
        anchors.topMargin: overlay.offset
        anchors.horizontalCenter: parent.horizontalCenter
        width: childrenRect.width
        height: childrenRect.height
        focus: true
        Keys.onEscapePressed: overlay.visible = false
    }
}
