import QtQuick
import Quickshell

Module {
    id: clock

    spacing: 8

    SystemClock {
        id: time

        precision: SystemClock.Minutes
    }

    Label {
        id: day

        anchors.verticalCenter: parent.verticalCenter
        color: Theme.text
        text: Qt.formatDate(time.date, "ddd dd MMM")
    }

    Label {
        anchors.baseline: day.baseline
        color: Theme.bright
        font.variableAxes: {
            "wght": 500
        }
        text: Qt.formatTime(time.date, "HH:mm")
    }

    Tooltip {
        target: clock
        active: clock.hovered

        Calendar {
            date: time.date
        }
    }
}
