import Quickshell.Services.Pipewire
import QtQuick

Rectangle {
    id: root

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool ready: sink !== null && sink.audio !== null
    readonly property bool muted: ready ? sink.audio.muted : false
    readonly property int volumePercent: ready ? Math.round(sink.audio.volume * 100) : 0

    readonly property string icon: {
        if (muted || volumePercent === 0) return "\uf026"
        if (volumePercent < 50) return "\uf027"
        return "\uf028"
    }

    visible: ready
    implicitWidth: audioText.implicitWidth + 16
    implicitHeight: 24
    radius: Theme.radius
    color: audioMouse.containsMouse ? Theme.surfaceHover : Theme.surface

    Behavior on color {
        ColorAnimation { duration: 150 }
    }

    Text {
        id: audioText
        anchors.centerIn: parent
        text: root.muted ? (root.icon + " Mute") : (root.icon + " " + root.volumePercent + "%")
        color: root.muted ? Theme.textMuted : Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize - 1
    }

    MouseArea {
        id: audioMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onClicked: {
            if (root.ready)
                root.sink.audio.muted = !root.sink.audio.muted
        }

        onWheel: (wheel) => {
            if (!root.ready) return
            const step = 0.05
            const delta = wheel.angleDelta.y > 0 ? step : -step
            const next = Math.max(0.0, Math.min(1.5, root.sink.audio.volume + delta))
            root.sink.audio.volume = next
        }
    }
}
