import QtQuick

Text {
    property bool filled: false

    color: Theme.accent
    font.family: Symbols.family
    font.pixelSize: 18
    font.variableAxes: ({
            "FILL": filled ? 1 : 0
        })
    renderType: Text.NativeRendering
}
