pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Module {
    id: github

    property var weeks: []
    property int total: 0
    property string error: ""
    readonly property var levels: ({
            NONE: 0.12,
            FIRST_QUARTILE: 0.35,
            SECOND_QUARTILE: 0.55,
            THIRD_QUARTILE: 0.78,
            FOURTH_QUARTILE: 1
        })

    onClicked: popup.visible = !popup.visible

    Icon {
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.subtle
        text: "󰊤"
    }

    Timer {
        interval: 15 * 60 * 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: query.running = true
    }

    Process {
        id: query

        command: [Config.gh, "api", "graphql", "-f", "query=query { viewer { contributionsCollection { contributionCalendar { totalContributions weeks { contributionDays { date contributionCount contributionLevel } } } } } }"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (text.trim() === "")
                    return;
                try {
                    const calendar = JSON.parse(text).data.viewer.contributionsCollection.contributionCalendar;
                    github.weeks = calendar.weeks;
                    github.total = calendar.totalContributions;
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

    PopupWindow {
        id: popup

        anchor.item: github
        anchor.edges: Edges.Bottom | Edges.Right
        anchor.gravity: Edges.Bottom | Edges.Left
        anchor.margins.bottom: -4
        anchor.adjustment: PopupAdjustment.Slide
        grabFocus: true
        implicitWidth: frame.implicitWidth
        implicitHeight: frame.implicitHeight
        color: "transparent"

        Rectangle {
            id: frame

            implicitWidth: content.implicitWidth + 2 * Theme.spacingPadding
            implicitHeight: content.implicitHeight + 2 * Theme.spacingPadding
            color: Theme.bg
            radius: Theme.radiusPopup
            border.width: Theme.borderPanel
            border.color: Theme.overlay

            Column {
                id: content

                anchors.centerIn: parent
                spacing: 8

                Label {
                    color: Theme.text
                    text: github.weeks.length > 0 ? `${github.total.toLocaleString(Qt.locale(), "f", 0)} contributions in the last year` : (github.error || "Loading contributions")
                }

                Item {
                    implicitWidth: github.weeks.length * 14 - 3
                    implicitHeight: 14

                    Repeater {
                        model: github.weeks

                        Label {
                            required property var modelData
                            required property int index

                            readonly property date first: new Date(modelData.contributionDays[0].date)

                            x: index * 14
                            visible: index > 0 && first.getUTCDate() <= 7
                            color: Theme.subtle
                            font.pixelSize: 11
                            text: Qt.locale().monthName(first.getUTCMonth(), Locale.ShortFormat)
                        }
                    }
                }

                Item {
                    implicitWidth: github.weeks.length * 14 - 3
                    implicitHeight: 7 * 14 - 3

                    Repeater {
                        model: github.weeks

                        Item {
                            id: week

                            required property var modelData
                            required property int index

                            x: index * 14

                            Repeater {
                                model: week.modelData.contributionDays

                                Rectangle {
                                    required property var modelData

                                    y: new Date(modelData.date).getUTCDay() * 14
                                    width: 11
                                    height: 11
                                    radius: 2
                                    color: Qt.tint(Theme.bg, Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, github.levels[modelData.contributionLevel] ?? 0))
                                }
                            }
                        }
                    }
                }

                Label {
                    visible: github.weeks.length > 0 && github.error !== ""
                    color: Theme.red
                    font.pixelSize: 11
                    text: github.error
                }
            }
        }
    }
}
