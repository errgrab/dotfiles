import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: wallpaper
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "erik-wallpaper"
    color: Theme.background

    Text {
        anchors.centerIn: parent
        text: [
            "             .             ",
            "            / \\            ",
            "           /   \\           ",
            "          /     \\          ",
            "         /   .   \\         ",
            "        /   / \\   \\        ",
            "       /___/   \\___\\       ",
            "       \\   \\   /   /       ",
            "        \\   \\ /   /        ",
            "         \\   '   /         ",
            "          \\     /          ",
            "           \\   /           ",
            "            \\ /            ",
            "             '             "
        ].join("\n")
        textFormat: Text.PlainText
        font.family: Theme.monoFamily
        font.pixelSize: Math.max(10, Math.min(18, Math.floor(wallpaper.width / 75)))
        color: Theme.muted
    }
}
