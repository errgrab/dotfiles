import QtQuick
import QtQuick.Controls

Item {
    id: root
    property string name: "app"
    property string description: ""
    property bool clickable: true
    signal clicked
    signal scrolled(real delta)
    implicitWidth: 28
    implicitHeight: Theme.barHeight

    Rectangle {
        anchors.fill: parent
        anchors.margins: 2
        radius: 3
        color: mouse.containsMouse && root.clickable ? Theme.hover : "transparent"
        Behavior on color { ColorAnimation { duration: Theme.duration } }
    }
    Icon {
        anchors.centerIn: parent
        name: root.name
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: root.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: if (root.clickable) root.clicked()
        onWheel: event => {
            if (root.clickable) root.scrolled(event.angleDelta.y);
        }
    }
    ToolTip {
        visible: mouse.containsMouse && root.description.length > 0
        delay: 500
        text: root.description
        contentItem: Text {
            text: root.description
            color: Theme.foreground
            font.family: Theme.fontFamily
            font.pixelSize: 12
            textFormat: Text.PlainText
        }
        background: Rectangle {
            color: Theme.surface
            border.color: Theme.border
            radius: 3
        }
    }
}
