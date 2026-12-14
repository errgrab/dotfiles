import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
    id: root
    property bool launcherOpen: false
    property var launcherScreen: null

    function toggleLauncher(output) {
        if (launcherOpen) {
            launcherOpen = false;
            return;
        }
        launcherScreen = output || Quickshell.screens.find(s => s.name === niriService.focusedOutput)
            || Quickshell.screens[0];
        if (launcherScreen) launcherOpen = true;
    }

    Niri { id: niriService }
    Status { id: systemStatus }

    Variants {
        model: Quickshell.screens
        delegate: Wallpaper {
            required property var modelData
            screen: modelData
        }
    }

    Variants {
        model: Quickshell.screens
        delegate: Bar {
            required property var modelData
            screen: modelData
            niri: niriService
            status: systemStatus
            onLauncherRequested: output => root.toggleLauncher(output)
        }
    }

    LazyLoader {
        active: root.launcherOpen
        Launcher {
            screen: root.launcherScreen
            onClosed: root.launcherOpen = false
        }
    }

    IpcHandler {
        target: "launcher"
        function toggle(): void { root.toggleLauncher(null); }
        function close(): void { root.launcherOpen = false; }
    }
}
