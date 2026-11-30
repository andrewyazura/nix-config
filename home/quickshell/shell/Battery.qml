import QtQuick
import Quickshell.Services.UPower

Icon {
    readonly property UPowerDevice device: UPower.displayDevice
    readonly property int capacity: Math.round(device.percentage * 100)
    readonly property bool charging: device.state === UPowerDeviceState.Charging

    color: capacity <= 15 && !charging ? Theme.red : Theme.text
    text: charging ? "battery_charging_full" : capacity >= 95 ? "battery_full" : `battery_${Math.floor(capacity / 15)}_bar`
}
