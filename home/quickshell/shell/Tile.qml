import QtQuick

Rectangle {
    id: tile

    enum Tone {
        Plain,
        On,
        Alert
    }

    property int tone: Tile.Plain
    property string icon: ""
    property bool filled: false
    property string title: ""
    property string detail: ""
    property bool clickable: false
    default property alias content: info.data
    readonly property color tint: tone === Tile.On ? Theme.accent : tone === Tile.Alert ? Theme.red : Theme.subtle
    readonly property color base: tone === Tile.On ? Qt.tint(Theme.bg, Qt.alpha(Theme.accent, 0.2)) : tone === Tile.Alert ? Qt.tint(Theme.bg, Qt.alpha(Theme.red, 0.16)) : Theme.raised

    signal clicked

    implicitHeight: 60
    radius: 12
    color: clickable && mouse.containsMouse ? Qt.lighter(base, 1.2) : base

    Icon {
        id: symbol

        anchors.left: parent.left
        anchors.leftMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        font.pixelSize: 20
        filled: tile.filled
        color: tile.tint
        text: tile.icon
    }

    Column {
        id: info

        anchors.left: symbol.right
        anchors.leftMargin: 10
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        Label {
            width: parent.width
            elide: Text.ElideRight
            color: Theme.bright
            font.pixelSize: 13
            font.weight: Font.DemiBold
            text: tile.title
        }

        Label {
            width: parent.width
            visible: text !== ""
            elide: Text.ElideRight
            font.pixelSize: 12
            text: tile.detail
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        z: -1
        enabled: tile.clickable
        hoverEnabled: true
        onClicked: tile.clicked()
    }
}
