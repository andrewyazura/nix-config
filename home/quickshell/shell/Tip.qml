import QtQuick
import QtQuick.Shapes

Shape {
    id: tip

    required property Item card
    required property real pointsAt
    readonly property real edge: Theme.borderPanel / 2

    x: Math.max(card.x + 18, Math.min(card.x + card.width - 18 - width, pointsAt - width / 2))
    y: card.y - height + Theme.borderPanel
    width: 14
    height: 6 + Theme.borderPanel
    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        strokeColor: "transparent"
        fillColor: Theme.bg
        startX: 0
        startY: tip.height

        PathLine {
            x: 0
            y: tip.height - tip.edge
        }
        PathLine {
            x: tip.width / 2
            y: tip.edge
        }
        PathLine {
            x: tip.width
            y: tip.height - tip.edge
        }
        PathLine {
            x: tip.width
            y: tip.height
        }
    }

    ShapePath {
        strokeColor: Theme.overlay
        strokeWidth: Theme.borderPanel
        fillColor: "transparent"
        startX: 0
        startY: tip.height - tip.edge

        PathLine {
            x: tip.width / 2
            y: tip.edge
        }
        PathLine {
            x: tip.width
            y: tip.height - tip.edge
        }
    }
}
