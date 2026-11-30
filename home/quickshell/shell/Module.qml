import QtQuick

Item {
    id: module

    default property alias content: row.data
    property int margin: 0
    property alias spacing: row.spacing
    readonly property alias hovered: mouse.containsMouse

    signal clicked(var event)
    signal scrolled(var event)

    implicitWidth: row.implicitWidth + 18 + 2 * margin
    implicitHeight: 32

    Row {
        id: row

        anchors.centerIn: parent
        spacing: 6
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        hoverEnabled: true
        onClicked: event => module.clicked(event)
        onWheel: event => module.scrolled(event)
    }
}
