import QtQuick
import Quickshell.Services.UPower

Module {
    id: battery

    readonly property UPowerDevice device: UPower.displayDevice
    readonly property int capacity: Math.round(device.percentage * 100)
    readonly property bool charging: device.state === UPowerDeviceState.Charging
    readonly property var icons: ["󰁺", "󰁼", "󰁾", "󰂀", "󰂂", "󰁹"]

    function duration(seconds: real): string {
        const minutes = Math.round(seconds / 60);
        return `${Math.floor(minutes / 60)} h ${minutes % 60} min`;
    }

    Icon {
        anchors.baseline: level.baseline
        text: battery.charging ? "󰂄" : battery.icons[Math.min(5, Math.floor(battery.capacity / 16))]
    }

    Label {
        id: level

        anchors.verticalCenter: parent.verticalCenter
        color: battery.capacity <= 15 && !battery.charging ? Theme.red : Theme.subtle
        text: `${battery.capacity}%`
    }

    Tooltip {
        target: battery
        active: battery.hovered

        Label {
            color: Theme.text
            text: {
                if (battery.device.timeToEmpty > 0)
                    return `Empty in ${battery.duration(battery.device.timeToEmpty)}`;
                if (battery.device.timeToFull > 0)
                    return `Full in ${battery.duration(battery.device.timeToFull)}`;
                return UPowerDeviceState.toString(battery.device.state);
            }
        }
    }
}
