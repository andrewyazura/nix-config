import QtQuick
import Quickshell

Item {
    id: clock

    anchors.verticalCenter: parent?.verticalCenter
    implicitWidth: row.implicitWidth
    implicitHeight: 34

    SystemClock {
        id: time

        precision: SystemClock.Minutes
    }

    Row {
        id: row

        anchors.verticalCenter: parent.verticalCenter
        spacing: 8

        Label {
            id: hours

            color: Theme.bright
            font.bold: true
            text: Qt.formatTime(time.date, "HH:mm")
        }

        Label {
            anchors.baseline: hours.baseline
            font.pixelSize: Theme.fontSizeBar - 1
            text: Qt.formatDate(time.date, "ddd dd MMM")
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: popup.visible = !popup.visible
    }

    PopupWindow {
        id: popup

        anchor.item: clock
        anchor.edges: Edges.Bottom
        anchor.gravity: Edges.Bottom
        anchor.margins.bottom: -8
        anchor.adjustment: PopupAdjustment.Slide
        grabFocus: true
        implicitWidth: frame.implicitWidth
        implicitHeight: frame.implicitHeight
        color: "transparent"

        Rectangle {
            id: frame

            implicitWidth: calendar.implicitWidth + 2 * Theme.spacingPadding
            implicitHeight: calendar.implicitHeight + 2 * Theme.spacingPadding
            color: Theme.bg
            radius: Theme.radiusPopup
            border.width: Theme.borderPanel
            border.color: Theme.overlay

            Calendar {
                id: calendar

                anchors.centerIn: parent
                date: time.date
            }
        }
    }
}
