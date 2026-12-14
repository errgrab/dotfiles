import QtQuick

Image {
    property string name: "app"
    source: Qt.resolvedUrl("assets/icons/" + name + ".svg")
    sourceSize.width: 24
    sourceSize.height: 24
    fillMode: Image.PreserveAspectFit
    smooth: true
    width: Theme.iconSize
    height: Theme.iconSize
}
