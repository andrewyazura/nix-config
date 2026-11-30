pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Rectangle {
    id: calendar

    property int offset: 0
    property real wheel: 0
    readonly property date today: clock.date
    readonly property date shown: new Date(today.getFullYear(), today.getMonth() + offset, 1)
    readonly property date start: new Date(shown.getFullYear(), shown.getMonth(), 1 - (shown.getDay() + 6) % 7)

    function isoWeek(day: date): int {
        const t = new Date(Date.UTC(day.getFullYear(), day.getMonth(), day.getDate()));
        t.setUTCDate(t.getUTCDate() + 4 - (t.getUTCDay() || 7));
        return Math.ceil(((t - Date.UTC(t.getUTCFullYear(), 0, 1)) / 86400000 + 1) / 7);
    }

    function dayOfYear(day: date): int {
        return Math.round((new Date(day.getFullYear(), day.getMonth(), day.getDate()) - new Date(day.getFullYear(), 0, 1)) / 86400000) + 1;
    }

    implicitWidth: side.x + side.implicitWidth + 15
    implicitHeight: side.y + side.implicitHeight + 1
    color: Theme.bg
    radius: 18
    border.width: Theme.borderPanel
    border.color: Theme.overlay

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    MouseArea {
        anchors.fill: parent
    }

    Rectangle {
        id: page

        x: 1
        y: 1
        width: 150
        height: parent.height - 2
        topLeftRadius: 17
        bottomLeftRadius: 17
        color: Theme.surface

        Rectangle {
            anchors.right: parent.right
            width: 1
            height: parent.height
            color: Theme.raised
        }

        Column {
            x: 16
            y: 18

            Label {
                color: Theme.accent
                font.pixelSize: 12
                font.bold: true
                font.letterSpacing: 1.7
                text: Qt.formatDate(calendar.today, "dddd").toUpperCase()
            }

            Label {
                topPadding: 6
                bottomPadding: 4
                color: Theme.bright
                font.pixelSize: 68
                font.weight: Font.ExtraBold
                font.letterSpacing: -2.7
                text: calendar.today.getDate()
            }

            Label {
                color: Theme.text
                font.pixelSize: 14
                text: Qt.formatDate(calendar.today, "MMMM yyyy")
            }
        }

        Column {
            x: 16
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 16
            spacing: 2

            Repeater {
                model: [["Week", calendar.isoWeek(calendar.today)], ["Day", calendar.dayOfYear(calendar.today)]]

                Row {
                    required property var modelData

                    spacing: 8

                    Label {
                        color: Theme.muted
                        font.pixelSize: 12
                        text: parent.modelData[0]
                    }

                    Label {
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        text: parent.modelData[1]
                    }
                }
            }
        }
    }

    Column {
        id: side

        x: page.width + 1 + 14
        y: 13
        spacing: 6
        bottomPadding: 12

        Item {
            width: days.width
            height: 28

            Label {
                anchors.left: parent.left
                anchors.leftMargin: 4
                anchors.right: buttons.left
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.text
                font.pixelSize: 14
                font.weight: Font.DemiBold
                text: Qt.formatDate(calendar.shown, calendar.shown.getFullYear() === calendar.today.getFullYear() ? "MMMM" : "MMM yyyy")
                elide: Text.ElideRight

                MouseArea {
                    anchors.fill: parent
                    onClicked: calendar.offset = 0
                }
            }

            Row {
                id: buttons

                anchors.right: parent.right
                spacing: 2

                Rectangle {
                    visible: calendar.offset !== 0
                    width: jump.implicitWidth + 16
                    height: 28
                    radius: 8
                    color: back.containsMouse ? Theme.raised : "transparent"

                    Label {
                        id: jump

                        anchors.centerIn: parent
                        color: back.containsMouse ? Theme.bright : Theme.accent
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        text: "Today"
                    }

                    MouseArea {
                        id: back

                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: calendar.offset = 0
                    }
                }

                Repeater {
                    model: [["chevron_left", -1], ["chevron_right", 1]]

                    Rectangle {
                        id: arrow

                        required property var modelData

                        width: 28
                        height: 28
                        radius: 8
                        color: mouse.containsMouse ? Theme.raised : "transparent"

                        Icon {
                            anchors.centerIn: parent
                            color: mouse.containsMouse ? Theme.bright : Theme.subtle
                            text: arrow.modelData[0]
                        }

                        MouseArea {
                            id: mouse

                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: calendar.offset += arrow.modelData[1]
                        }
                    }
                }
            }
        }

        Grid {
            id: days

            columns: 7

            Repeater {
                model: 7

                Label {
                    required property int index

                    width: 30
                    height: 18
                    horizontalAlignment: Text.AlignHCenter
                    color: Theme.muted
                    font.pixelSize: 11
                    text: Qt.locale().dayName((index + 1) % 7, Locale.ShortFormat).slice(0, 2)
                }
            }

            Repeater {
                model: 42

                Rectangle {
                    id: cell

                    required property int index
                    readonly property date day: new Date(calendar.start.getFullYear(), calendar.start.getMonth(), calendar.start.getDate() + index)
                    readonly property bool inMonth: day.getMonth() === calendar.shown.getMonth()
                    readonly property bool today: inMonth && day.toDateString() === calendar.today.toDateString()

                    width: 30
                    height: 27
                    radius: 7
                    color: today ? Theme.accent : "transparent"

                    Label {
                        anchors.centerIn: parent
                        color: cell.today ? Theme.sunken : !cell.inMonth ? Theme.overlay : cell.index % 7 >= 5 ? Theme.orange : Theme.text
                        font.pixelSize: 12
                        font.bold: cell.today
                        text: cell.day.getDate()
                    }
                }
            }
        }
    }

    MouseArea {
        anchors.fill: side
        acceptedButtons: Qt.NoButton
        onWheel: event => {
            calendar.wheel += event.angleDelta.y;
            const steps = Math.trunc(calendar.wheel / 120);
            calendar.offset -= steps;
            calendar.wheel -= steps * 120;
        }
    }
}
