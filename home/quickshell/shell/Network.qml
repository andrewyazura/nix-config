pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking

Singleton {
    id: network

    property string defaultRoute: ""
    readonly property string iface: Config.networkInterface || defaultRoute
    readonly property NetworkDevice device: Networking.devices.values.find(d => d.name === iface) ?? null
    readonly property bool connected: device?.connected ?? false
    readonly property bool wifi: device?.type === DeviceType.Wifi
    readonly property string essid: wifi ? (device.networks.values.find(n => n.connected)?.name ?? "") : ""
    property string address: ""
    property real rate: 0
    property real lastBytes: -1
    property real lastTime: 0

    function sample(bytes: real): void {
        const now = Date.now();
        if (lastBytes >= 0 && now > lastTime)
            rate = Math.max(0, bytes - lastBytes) * 1000 / (now - lastTime);
        lastBytes = bytes;
        lastTime = now;
    }

    function format(value: real): string {
        const units = ["", "k", "M", "G", "T", "P"];
        let scale = 0;
        while (scale < units.length - 1 && value >= 1000) {
            value /= 1000;
            scale++;
        }
        return `${value.toFixed(1)}${units[scale]}B/s`;
    }

    function refreshAddress(): void {
        addressQuery.running = true;
    }

    onIfaceChanged: {
        lastBytes = -1;
        rate = 0;
    }
    onConnectedChanged: addressQuery.running = true

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (Config.networkInterface === "")
                route.reload();
            if (network.connected)
                rx.reload();
        }
    }

    FileView {
        id: route

        path: Config.networkInterface === "" ? "/proc/net/route" : ""
        onLoaded: {
            const routes = text().trim().split("\n").slice(1).map(line => line.split(/\s+/)).filter(f => f[1] === "00000000").sort((a, b) => a[6] - b[6]);
            network.defaultRoute = routes.length > 0 ? routes[0][0] : "";
        }
    }

    FileView {
        id: rx

        path: network.connected ? `/sys/class/net/${network.iface}/statistics/rx_bytes` : ""
        onLoaded: network.sample(parseInt(text()))
    }

    Process {
        id: addressQuery

        command: ["ip", "-4", "-o", "address", "show", "dev", network.iface]
        stdout: StdioCollector {
            onStreamFinished: network.address = text.match(/inet ([^\/\s]+)/)?.[1] ?? ""
        }
    }
}
