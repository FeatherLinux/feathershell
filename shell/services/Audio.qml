pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

// Default output volume and mute, through Quickshell's native Pipewire binding.
Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property bool ready: sink?.ready ?? false
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property real volume: sink?.audio?.volume ?? 0

    readonly property string icon: {
        if (muted || volume <= 0.001) return "volume_off";
        if (volume < 0.34) return "volume_mute";
        if (volume < 0.67) return "volume_down";
        return "volume_up";
    }

    function setVolume(v) {
        if (!ready || !sink.audio) return;
        sink.audio.muted = false;
        sink.audio.volume = Math.max(0, Math.min(1, v));
    }

    function toggleMute() {
        if (ready && sink.audio) sink.audio.muted = !sink.audio.muted;
    }

    // Binds the node so its audio properties stay live.
    PwObjectTracker {
        objects: [root.sink]
    }
}
