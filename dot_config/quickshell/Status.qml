import QtQuick
import Quickshell
import Quickshell.Services.UPower
import Quickshell.Services.Pipewire
import Quickshell.Networking

Item {
    id: root
    visible: false
    readonly property var battery: UPower.displayDevice
    readonly property bool hasBattery: battery.ready && battery.type === UPowerDeviceType.Battery && battery.isPresent
    readonly property int batteryPercent: hasBattery ? Math.round(battery.percentage * 100) : 0
    readonly property bool charging: hasBattery && !UPower.onBattery
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var audio: sink ? sink.audio : null
    readonly property bool muted: audio ? audio.muted : true
    readonly property int volume: audio ? Math.round(audio.volume * 100) : 0
    readonly property var network: {
        const devices = Array.from(Networking.devices.values);
        return devices.find(d => d.connected && d.type === DeviceType.Wired)
            || devices.find(d => d.connected) || null;
    }
    readonly property string networkIcon: !network ? "wifi-off" :
        network.type === DeviceType.Wired ? "ethernet" : "wifi"
    readonly property string time: Qt.formatDateTime(clock.date, "HH:mm")
    readonly property string date: Qt.formatDateTime(clock.date, "dddd, dd MMMM yyyy")

    function toggleMute() {
        if (audio) audio.muted = !audio.muted;
    }

    function changeVolume(delta) {
        if (audio) audio.volume = Math.max(0, Math.min(1, audio.volume + delta));
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    PwObjectTracker {
        objects: root.sink ? [root.sink] : []
    }
}
