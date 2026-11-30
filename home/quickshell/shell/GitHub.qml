pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Io

Rectangle {
    id: github

    property var weeks: []
    property string error: ""
    readonly property var shown: weeks.slice(-26)
    readonly property int total: shown.reduce((sum, week) => sum + week.contributionDays.reduce((days, day) => days + day.contributionCount, 0), 0)
    readonly property var levels: ({
            NONE: 0.12,
            FIRST_QUARTILE: 0.35,
            SECOND_QUARTILE: 0.55,
            THIRD_QUARTILE: 0.78,
            FOURTH_QUARTILE: 1
        })
    readonly property string mark: "M8 0C3.58 0 0 3.58 0 8c0 3.54 2.29 6.53 5.47 7.59.4.07.55-.17.55-.38 0-.19-.01-.82-.01-1.49-2.01.37-2.53-.49-2.69-.94-.09-.23-.48-.94-.82-1.13-.28-.15-.68-.52-.01-.53.63-.01 1.08.58 1.23.82.72 1.21 1.87.87 2.33.66.07-.52.28-.87.51-1.07-1.78-.2-3.64-.89-3.64-3.95 0-.87.31-1.59.82-2.15-.08-.2-.36-1.02.08-2.12 0 0 .67-.21 2.2.82.64-.18 1.32-.27 2-.27.68 0 1.36.09 2 .27 1.53-1.04 2.2-.82 2.2-.82.44 1.1.16 1.92.08 2.12.51.56.82 1.27.82 2.15 0 3.07-1.87 3.75-3.65 3.95.29.25.54.73.54 1.48 0 1.07-.01 1.93-.01 2.2 0 .21.15.46.55.38A8.013 8.013 0 0016 8c0-4.42-3.58-8-8-8z"

    implicitHeight: content.implicitHeight + 24
    radius: 12
    color: Theme.sunken

    Timer {
        interval: 15 * 60 * 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: query.running = true
    }

    Process {
        id: query

        command: [Config.gh, "api", "graphql", "-f", "query=query { viewer { contributionsCollection { contributionCalendar { weeks { contributionDays { date contributionCount contributionLevel } } } } } }"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (text.trim() === "")
                    return;
                try {
                    github.weeks = JSON.parse(text).data.viewer.contributionsCollection.contributionCalendar.weeks;
                    github.error = "";
                } catch (error) {
                    github.error = `${error}`;
                }
            }
        }
        stderr: StdioCollector {
            onStreamFinished: if (text.trim() !== "")
                github.error = text.trim().split("\n")[0]
        }
    }

    Column {
        id: content

        x: 12
        y: 12
        width: parent.width - 24
        spacing: 8

        Row {
            spacing: 8

            Image {
                anchors.verticalCenter: parent.verticalCenter
                width: 16
                height: 16
                sourceSize: Qt.size(32, 32)
                source: `data:image/svg+xml;utf8,${encodeURIComponent(`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 16"><path fill="${Theme.text}" d="${github.mark}"/></svg>`)}`
            }

            Label {
                id: count

                anchors.verticalCenter: parent.verticalCenter
                visible: github.shown.length > 0
                color: Theme.bright
                font.pixelSize: 13
                font.weight: Font.DemiBold
                text: github.total.toLocaleString(Qt.locale(), "f", 0)
            }

            Label {
                anchors.baseline: count.baseline
                font.pixelSize: 13
                text: github.shown.length > 0 ? "contributions in the last 26 weeks" : (github.error || "Loading contributions")
            }
        }

        Item {
            visible: github.shown.length > 0
            implicitWidth: github.shown.length * 12 - 3
            implicitHeight: 7 * 12 - 3

            Repeater {
                model: github.shown

                Item {
                    id: week

                    required property var modelData
                    required property int index

                    x: index * 12

                    Repeater {
                        model: week.modelData.contributionDays

                        Rectangle {
                            required property var modelData

                            y: new Date(modelData.date).getUTCDay() * 12
                            width: 9
                            height: 9
                            radius: 2
                            color: Qt.tint(Theme.bg, Qt.alpha(Theme.accent, github.levels[modelData.contributionLevel] ?? 0))
                        }
                    }
                }
            }
        }

        Label {
            visible: github.shown.length > 0 && github.error !== ""
            width: parent.width
            elide: Text.ElideRight
            color: Theme.red
            font.pixelSize: 11
            text: github.error
        }
    }
}
