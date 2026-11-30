import QtQuick
import QtQuick.Shapes

Item {
    id: root

    property real logoHeight: 150

    readonly property real halfWidth: 295.55
    readonly property real halfHeight: 140.55
    readonly property real svgScale: logoHeight / 1995.3225303193467
    readonly property real unit: svgScale * 5678.413835904816 / 400

    property real time
    readonly property real head: (time / 320) % 6
    readonly property int slot: Math.floor(time / 80)
    readonly property real strength: {
        if (slot === 12)
            return 0.5;
        if (slot >= 29 && slot <= 33)
            return [1.0, 0.45, 0.85, 0.3, 0.12][slot - 29];
        return 0;
    }

    readonly property var lambda: [[-624.0, 249.415], [-496.0, 27.713], [64.0, 997.661], [-192.0, 997.661], [-320.0, 775.959], [-448.0, 997.661], [-576.0, 997.661], [-640.0, 886.81], [-448.0, 554.256]]
    readonly property var gradients: [["#3e5993", "#4564a5", "#4d6fb7"], ["#6d9bbc", "#72a9cf", "#77b6e1"]]

    readonly property var blocks: {
        if (strength <= 0)
            return [];
        let state = Math.imul(slot + 1, 0x9e3779b9) >>> 0;
        const next = () => {
            state = (state + 0x6d2b79f5) >>> 0;
            let t = state;
            t = Math.imul(t ^ (t >>> 15), t | 1);
            t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
            return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
        };
        const randint = (low, high) => low + Math.floor(next() * (high - low + 1));
        const result = [];
        for (let n = randint(0, Math.round(8 * strength)); n > 0; n--) {
            const w = randint(20, 70);
            const h = randint(6, 16);
            const x = randint(68, 68 + 456 - w);
            const y = randint(0, 400 - h);
            const color = next() < 0.5 ? "#00aaff" : "#ff2a6d";
            if (y + h <= 2 * halfHeight)
                result.push({ x, y, w, h, color });
        }
        return result;
    }

    implicitWidth: 2 * halfWidth * unit
    implicitHeight: 2 * halfHeight * unit

    NumberAnimation on time {
        from: 0
        to: 3840
        duration: 3840
        loops: Animation.Infinite
    }

    Item {
        anchors.fill: parent
        layer.enabled: true
        layer.effect: ShaderEffect {
            property real strength: root.strength
            property real seed: root.slot
            property point unit: Qt.point(1 / (2 * root.halfWidth), 1 / (2 * root.halfHeight))

            fragmentShader: Qt.resolvedUrl("glitch.frag.qsb")
        }

        Repeater {
            model: 6

            Shape {
                required property int index

                anchors.centerIn: parent
                width: 2304
                height: 2304
                scale: root.svgScale
                rotation: 60 * index
                opacity: 0.3 + 0.7 * Math.max(0, 1 - ((root.head - index + 6) % 6) / 2)
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    strokeWidth: -1
                    strokeColor: "transparent"
                    fillGradient: LinearGradient {
                        x1: 512
                        y1: 1152
                        x2: 960
                        y2: 1927.959

                        GradientStop {
                            position: 0
                            color: root.gradients[index % 2][0]
                        }
                        GradientStop {
                            position: 0.25
                            color: root.gradients[index % 2][1]
                        }
                        GradientStop {
                            position: 1
                            color: root.gradients[index % 2][2]
                        }
                    }

                    PathPolyline {
                        path: root.lambda.map(p => Qt.point(p[0] + 1152, p[1] + 1152))
                    }
                }
            }
        }
    }

    Repeater {
        model: root.blocks

        Rectangle {
            required property var modelData

            x: modelData.x * root.unit
            y: modelData.y * root.unit
            width: modelData.w * root.unit
            height: modelData.h * root.unit
            color: modelData.color
        }
    }
}
