import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "Search.js" as Search

PanelWindow {
    id: launcher
    signal closed
    property var results: Search.search(DesktopEntries.applications.values, query.text)
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    WlrLayershell.namespace: "erik-launcher"
    color: "#b0000000"

    function launch(entry) {
        if (!entry) return;
        if (entry.runInTerminal) {
            Quickshell.execDetached({
                command: ["foot", "-e"].concat(Array.from(entry.command)),
                workingDirectory: entry.workingDirectory
            });
        } else {
            entry.execute();
        }
        closed();
    }

    onResultsChanged: {
        if (list) {
            list.currentIndex = results.length ? 0 : -1;
            list.positionViewAtBeginning();
        }
    }

    function moveSelection(delta) {
        if (!results.length) return;
        list.currentIndex = (list.currentIndex + delta + results.length) % results.length;
        list.positionViewAtIndex(list.currentIndex, ListView.Contain);
    }

    MouseArea {
        anchors.fill: parent
        onClicked: launcher.closed()
    }

    Rectangle {
        id: panel
        anchors.centerIn: parent
        width: Math.min(parent.width - 32, 500)
        height: Math.min(parent.height - 32, 414)
        radius: 5
        color: Theme.surface
        border.width: 1
        border.color: Theme.border
        opacity: 0
        Component.onCompleted: opacity = 1
        Behavior on opacity { NumberAnimation { duration: Theme.duration } }

        // Keep clicks on the dialog from closing it.
        MouseArea { anchors.fill: parent; onClicked: query.forceActiveFocus() }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 13
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                spacing: 9
                Icon { name: "search"; Layout.preferredWidth: 19; Layout.preferredHeight: 19 }
                Item {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 34
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Search applications"
                        color: Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: 15
                        visible: query.text.length === 0
                    }
                    TextInput {
                        id: query
                        anchors.fill: parent
                        verticalAlignment: TextInput.AlignVCenter
                        font.family: Theme.fontFamily
                        font.pixelSize: 15
                        color: Theme.foreground
                        selectionColor: Theme.foreground
                        selectedTextColor: Theme.background
                        clip: true
                        focus: true
                        Keys.onPressed: event => {
                            if (event.key === Qt.Key_Escape) {
                                launcher.closed();
                            } else if (event.key === Qt.Key_Down
                                       || (event.key === Qt.Key_N && (event.modifiers & Qt.ControlModifier))) {
                                launcher.moveSelection(1);
                            } else if (event.key === Qt.Key_Up
                                       || (event.key === Qt.Key_P && (event.modifiers & Qt.ControlModifier))) {
                                launcher.moveSelection(-1);
                            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                launcher.launch(launcher.results[list.currentIndex]);
                            } else {
                                return;
                            }
                            event.accepted = true;
                        }
                    }
                }
                Text { text: "esc"; color: Theme.muted; font.family: Theme.monoFamily; font.pixelSize: 11 }
            }

            Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.border }

            ListView {
                id: list
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: launcher.results
                currentIndex: 0
                spacing: 3
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                delegate: Rectangle {
                    id: row
                    required property var modelData
                    required property int index
                    width: ListView.view.width - 8
                    height: 43
                    radius: 3
                    color: ListView.isCurrentItem || pointer.containsMouse ? Theme.hover : "transparent"
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 9
                        spacing: 10

                        Item {
                            Layout.preferredWidth: 25
                            Layout.preferredHeight: 25
                            Image {
                                id: appIcon
                                anchors.fill: parent
                                source: row.modelData.icon ? Quickshell.iconPath(row.modelData.icon, true) : ""
                                fillMode: Image.PreserveAspectFit
                                sourceSize.width: 32
                                sourceSize.height: 32
                                visible: status === Image.Ready
                            }
                            Icon {
                                name: "app"
                                anchors.centerIn: parent
                                visible: !appIcon.visible
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            text: row.modelData.name
                            textFormat: Text.PlainText
                            color: Theme.foreground
                            font.family: Theme.fontFamily
                            font.pixelSize: 14
                            elide: Text.ElideRight
                        }

                        Icon {
                            name: "enter"
                            visible: row.ListView.isCurrentItem
                        }
                    }
                    MouseArea {
                        id: pointer
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: launcher.launch(row.modelData)
                    }
                }

                Text {
                    anchors.centerIn: parent
                    visible: list.count === 0
                    text: "No matching applications"
                    color: Theme.muted
                    font.pixelSize: 14
                }
            }
        }
    }

    Component.onCompleted: query.forceActiveFocus()
}
