pragma ComponentBehavior: Bound

import QtQuick

Column {
    id: calendar

    required property date date

    readonly property int year: date.getFullYear()
    readonly property int month: date.getMonth()
    readonly property int firstDay: Qt.locale().firstDayOfWeek % 7
    readonly property int offset: (new Date(year, month, 1).getDay() - firstDay + 7) % 7
    readonly property int days: new Date(year, month + 1, 0).getDate()

    component Cell: Text {
        color: Theme.text
        font.family: Theme.fontMono
        font.pointSize: Theme.fontSizeBar * 0.75 / 1.2
        renderType: Text.NativeRendering
    }

    Label {
        color: Theme.text
        font.pixelSize: Theme.fontSizeBar * 1.2
        text: Qt.formatDate(calendar.date, "yyyy MMMM")
    }

    Cell {
        font.bold: true
        text: Qt.formatDate(calendar.date, "MMMM yyyy")
    }

    Grid {
        columns: 7
        columnSpacing: space.advanceWidth

        TextMetrics {
            id: space

            font.family: Theme.fontMono
            font.pointSize: Theme.fontSizeBar * 0.75 / 1.2
            text: " "
        }

        Repeater {
            model: 7

            Cell {
                required property int index

                color: Theme.subtle
                text: Qt.locale().dayName((calendar.firstDay + index) % 7, Locale.ShortFormat).slice(0, 2)
            }
        }

        Repeater {
            model: calendar.offset + calendar.days

            Rectangle {
                required property int index

                readonly property int day: index - calendar.offset + 1
                readonly property bool today: day === calendar.date.getDate()

                implicitWidth: number.implicitWidth
                implicitHeight: number.implicitHeight
                color: today ? Theme.accent : "transparent"

                Cell {
                    id: number

                    color: parent.today ? Theme.bg : Theme.text
                    font.bold: parent.today
                    text: parent.day < 1 ? "  " : String(parent.day).padStart(2, " ")
                }
            }
        }
    }
}
