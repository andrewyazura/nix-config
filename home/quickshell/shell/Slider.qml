import QtQuick

Item {
    id: slider

    property string icon: ""
    property bool filled: false
    property bool muted: false
    property real value: 0
    property string label: ""
    default property alias trailing: trail.data

    signal moved(real value)
    signal iconClicked

    implicitHeight: 24

    MouseArea {
        id: scroll

        property real delta: 0

        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        onWheel: event => {
            scroll.delta += event.angleDelta.y;
            const notches = Math.trunc(scroll.delta / 120);
            scroll.delta -= notches * 120;
            if (notches !== 0)
                slider.moved(Math.min(1, Math.max(0, slider.value + notches * 0.02)));
        }
    }

    Icon {
        id: symbol

        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: 22
        horizontalAlignment: Text.AlignHCenter
        font.pixelSize: 20
        filled: slider.filled
        color: slider.muted ? Theme.red : Theme.subtle
        text: slider.icon

        MouseArea {
            anchors.fill: parent
            onClicked: slider.iconClicked()
        }
    }

    Item {
        id: trail

        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: 20
        height: parent.height
    }

    Label {
        id: level

        anchors.right: trail.left
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        width: 40
        horizontalAlignment: Text.AlignRight
        font.pixelSize: 12
        text: slider.label
    }

    Item {
        id: track

        anchors.left: symbol.right
        anchors.leftMargin: 12
        anchors.right: level.left
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        height: parent.height

        readonly property real fraction: Math.min(1, Math.max(0, slider.value))

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 8
            radius: 4
            color: Theme.overlay

            Rectangle {
                width: parent.width * track.fraction
                height: parent.height
                radius: parent.radius
                color: Theme.muted
                gradient: slider.muted ? null : fill
            }
        }

        Gradient {
            id: fill

            orientation: Gradient.Horizontal

            GradientStop {
                position: 0
                color: Theme.accent
            }
            GradientStop {
                position: 1
                color: Theme.accentAlt
            }
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            x: parent.width * track.fraction - width / 2
            width: 16
            height: 16
            radius: 8
            color: slider.muted ? Theme.subtle : Theme.bright
        }

        MouseArea {
            function move(x: real): void {
                slider.moved(Math.min(1, Math.max(0, x / width)));
            }

            anchors.fill: parent
            onPressed: event => move(event.x)
            onPositionChanged: event => move(event.x)
        }
    }
}
