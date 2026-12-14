pragma Singleton
import QtQuick

QtObject {
    readonly property color background: "#000000"
    readonly property color surface: "#111111"
    readonly property color hover: "#222222"
    readonly property color border: "#333333"
    readonly property color muted: "#888888"
    readonly property color foreground: "#eeeeee"
    readonly property color active: "#ffffff"

    property string fontFamily: "sans-serif"
    property string monoFamily: "monospace"
    property int barHeight: 30
    property int iconSize: 16
    property bool animations: true
    readonly property int duration: animations ? 110 : 0
}
