import QtQuick
import Quickshell
import Quickshell.Io
import "State.js" as State

Item {
    id: root
    visible: false
    property var workspaces: []
    readonly property string focusedOutput: {
        const ws = workspaces.find(w => w.is_focused);
        return ws ? (ws.output || "") : "";
    }

    function onOutput(output) {
        return State.forOutput(workspaces, output);
    }

    function focusWorkspace(workspace) {
        if (!workspace || !workspace.output) return;
        // Indexes are relative to the focused monitor. Pass arguments, not shell text.
        Quickshell.execDetached(["sh", "-c",
            'niri msg action focus-monitor "$1" && niri msg action focus-workspace "$2"',
            "sh", workspace.output, String(workspace.idx)]);
    }

    Process {
        id: stream
        command: ["niri", "msg", "--json", "event-stream"]
        stdout: SplitParser {
            onRead: line => {
                try {
                    const next = State.applyWorkspaces(root.workspaces, JSON.parse(line));
                    if (next !== root.workspaces) root.workspaces = next;
                } catch (error) {
                    console.warn("Niri event ignored:", error);
                }
            }
        }
        onExited: {
            root.workspaces = [];
            reconnect.restart();
        }
    }

    Timer {
        id: reconnect
        interval: 3000
        onTriggered: stream.running = true
    }

    Component.onCompleted: stream.running = true
}
