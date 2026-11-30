import QtQuick
import Quickshell

Item {
    id: clock

    signal clicked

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
        onClicked: clock.clicked()
    }
}
