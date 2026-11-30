import QtQuick
import Quickshell

PopupWindow {
    id: tooltip

    required property Item target
    property bool active: false
    default property alias content: column.data

    anchor.item: target
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
    anchor.margins.bottom: -4
    anchor.adjustment: PopupAdjustment.Slide
    implicitWidth: frame.implicitWidth
    implicitHeight: frame.implicitHeight
    color: "transparent"
    visible: false

    onActiveChanged: {
        if (active) {
            delay.restart();
        } else {
            delay.stop();
            visible = false;
        }
    }

    Timer {
        id: delay

        interval: 500
        onTriggered: tooltip.visible = true
    }

    Rectangle {
        id: frame

        implicitWidth: column.implicitWidth + 28
        implicitHeight: column.implicitHeight + 28
        color: Theme.bg
        radius: Theme.radiusPopup
        border.width: Theme.borderPanel
        border.color: Theme.overlay

        Column {
            id: column

            anchors.centerIn: parent
        }
    }
}
