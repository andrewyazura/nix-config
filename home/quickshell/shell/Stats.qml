import QtQuick
import QtQuick.Layouts
import Quickshell.Io

Item {
    id: stats

    property bool active: false
    property string hwmon: ""
    property var last: null
    property real cpu: -1
    property real ram: -1
    property real temperature: -1

    implicitHeight: row.implicitHeight
    onActiveChanged: if (!active) {
        last = null;
        cpu = -1;
    }

    Timer {
        interval: 2000
        running: stats.active
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            stat.reload();
            meminfo.reload();
            if (stats.hwmon !== "")
                sensor.reload();
        }
    }

    FileView {
        id: stat

        path: stats.active ? "/proc/stat" : ""
        onLoaded: {
            const fields = text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number);
            const total = fields.reduce((a, b) => a + b, 0);
            const idle = fields[3] + fields[4];
            if (stats.last && total > stats.last.total)
                stats.cpu = 100 * (1 - (idle - stats.last.idle) / (total - stats.last.total));
            stats.last = {
                total,
                idle
            };
        }
    }

    FileView {
        id: meminfo

        path: stats.active ? "/proc/meminfo" : ""
        onLoaded: {
            const value = key => parseInt(text().match(new RegExp(`^${key}:\\s+(\\d+)`, "m"))[1]);
            stats.ram = (value("MemTotal") - value("MemAvailable")) / 1024 / 1024;
        }
    }

    FileView {
        id: sensor

        path: stats.active && stats.hwmon !== "" ? `${stats.hwmon}/temp1_input` : ""
        onLoaded: stats.temperature = parseInt(text()) / 1000
    }

    Process {
        running: true
        command: ["sh", "-c", "for h in /sys/class/hwmon/hwmon*; do [ \"$(cat $h/name)\" = k10temp ] && echo $h; done"]
        stdout: StdioCollector {
            onStreamFinished: stats.hwmon = text.trim().split("\n")[0]
        }
    }

    RowLayout {
        id: row

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 2
        anchors.rightMargin: 2

        Stat {
            name: "CPU"
            value: stats.cpu < 0 ? "–" : `${Math.round(stats.cpu)}%`
        }

        Item {
            Layout.fillWidth: true
        }

        Stat {
            name: "RAM"
            value: stats.ram < 0 ? "–" : `${stats.ram.toFixed(1)} GiB`
        }

        Item {
            Layout.fillWidth: true
            visible: stats.hwmon !== ""
        }

        Stat {
            visible: stats.hwmon !== ""
            name: "Temp"
            value: stats.temperature < 0 ? "–" : `${Math.round(stats.temperature)} °C`
        }
    }

    component Stat: Row {
        property string name
        property string value

        spacing: 6

        Label {
            font.pixelSize: 12
            text: parent.name
        }

        Label {
            color: Theme.yellow
            font.pixelSize: 12
            text: parent.value
        }
    }
}
