import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: bar
    required property var niri
    required property var status
    signal launcherRequested(var output)
    anchors { top: true; left: true; right: true }
    implicitHeight: Theme.barHeight
    color: Theme.background
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "erik-bar"

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        spacing: 6

        IconButton {
            name: "launcher"
            description: "Applications"
            onClicked: bar.launcherRequested(bar.screen)
        }

        Rectangle {
            Layout.preferredWidth: 1
            Layout.preferredHeight: 14
            color: Theme.border
        }

        Row {
            id: workspaces
            Layout.maximumWidth: Math.max(40, bar.width * 0.40)
            clip: true
            spacing: 3
            Repeater {
                model: bar.screen ? bar.niri.onOutput(bar.screen.name) : []
                delegate: Item {
                    id: workspace
                    required property var modelData
                    width: modelData.is_active ? 24 : 14
                    height: Theme.barHeight
                    Behavior on width { NumberAnimation { duration: Theme.duration } }
                    Rectangle {
                        anchors.centerIn: parent
                        width: workspace.modelData.is_active ? 17 : 6
                        height: 6
                        radius: 3
                        color: workspace.modelData.is_active ? Theme.active
                            : workspace.modelData.is_urgent ? Theme.foreground
                            : workspace.modelData.active_window_id != null ? Theme.muted : Theme.border
                        Behavior on width { NumberAnimation { duration: Theme.duration } }
                        Behavior on color { ColorAnimation { duration: Theme.duration } }
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: bar.niri.focusWorkspace(workspace.modelData)
                    }
                }
            }
        }

        Item { Layout.fillWidth: true }

        IconButton {
            name: bar.status.networkIcon
            description: bar.status.network ? bar.status.network.name : "Network disconnected"
            clickable: false
        }
        IconButton {
            visible: bar.status.audio !== null
            name: bar.status.muted || bar.status.volume === 0 ? "volume-off" : "volume"
            description: bar.status.muted ? "Muted" : bar.status.volume + "%"
            onClicked: bar.status.toggleMute()
            onScrolled: delta => { if (delta !== 0) bar.status.changeVolume(delta > 0 ? 0.05 : -0.05); }
        }

        IconButton {
            visible: bar.status.hasBattery
            name: bar.status.charging ? "battery-charging" :
                bar.status.batteryPercent <= 20 ? "battery-low" :
                bar.status.batteryPercent <= 55 ? "battery-medium" : "battery-full"
            description: bar.status.batteryPercent + "%" + (bar.status.charging ? " · plugged in" : "")
            clickable: false
        }

        Rectangle {
            Layout.preferredWidth: 1
            Layout.preferredHeight: 14
            color: Theme.border
        }

        Item {
            Layout.preferredWidth: 55
            Layout.fillHeight: true
            Text {
                anchors.centerIn: parent
                text: bar.status.time
                color: Theme.foreground
                font.family: Theme.monoFamily
                font.pixelSize: 13
            }
        }
    }
    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: Theme.border
    }
}
