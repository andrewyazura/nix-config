import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: overlay

    default property alias content: holder.data
    required property real offset
    property real centerX: -1

    signal clickedOutside(real x, real y, int button)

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
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        onClicked: event => {
            if (event.button === Qt.LeftButton)
                overlay.visible = false;
            overlay.clickedOutside(event.x, event.y, event.button);
        }
    }

    Item {
        id: holder

        anchors.top: parent.top
        anchors.topMargin: overlay.offset
        x: overlay.centerX < 0 ? (parent.width - width) / 2 : Math.max(Theme.spacingEdge, Math.min(parent.width - width - Theme.spacingEdge, overlay.centerX - width / 2))
        width: childrenRect.width
        height: childrenRect.height
        focus: true
        Keys.onEscapePressed: overlay.visible = false
    }

    Tip {
        visible: overlay.centerX >= 0
        card: holder
        pointsAt: overlay.centerX
    }
}
