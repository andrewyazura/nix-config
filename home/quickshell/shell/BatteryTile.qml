import QtQuick
import Quickshell.Services.UPower

Tile {
    readonly property UPowerDevice device: UPower.displayDevice
    readonly property int capacity: Math.round(device.percentage * 100)
    readonly property bool charging: device.state === UPowerDeviceState.Charging

    function duration(seconds: real): string {
        const minutes = Math.round(seconds / 60);
        return `${Math.floor(minutes / 60)} h ${minutes % 60} min`;
    }

    tone: capacity <= 15 && !charging ? Tile.Alert : Tile.On
    icon: charging ? "battery_charging_full" : capacity >= 95 ? "battery_full" : `battery_${Math.floor(capacity / 15)}_bar`
    title: `${capacity}%`
    detail: {
        if (device.timeToEmpty > 0)
            return `${duration(device.timeToEmpty)} left`;
        if (device.timeToFull > 0)
            return `Full in ${duration(device.timeToFull)}`;
        return UPowerDeviceState.toString(device.state);
    }
}
