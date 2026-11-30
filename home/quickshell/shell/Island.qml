import QtQuick

Rectangle {
    default property alias content: row.data
    property alias spacing: row.spacing

    implicitWidth: row.implicitWidth + 28
    implicitHeight: 34
    radius: height / 2
    color: Theme.bg
    border.width: Theme.borderPanel
    border.color: Theme.raised

    Row {
        id: row

        anchors.centerIn: parent
        spacing: 14
    }
}
