import Quickshell
import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: osdWindow

    anchors.bottom: true
    margins.bottom: 64
    exclusiveZone: 0
    color: "transparent"
    visible: shown

    implicitWidth: 230
    implicitHeight: 46

    property bool shown: false
    property string mode: "audio" // "audio" | "brightness"
    property bool _audioInit: false
    property bool _brightInit: false
    property int _lastVolPct: -1
    property bool _lastMuted: false
    property int _lastBrightPct: -1

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool audioReady: sink !== null && sink.audio !== null
    readonly property bool muted: audioReady ? sink.audio.muted : false
    readonly property int volumePct: audioReady ? Math.round(sink.audio.volume * 100) : 0
    readonly property int brightPct: BrightnessService.percent

    function trigger(newMode) {
        osdWindow.mode = newMode
        osdWindow.shown = true
        hideTimer.restart()
    }

    onVolumePctChanged: {
        if (!audioReady)
            return
        if (!_audioInit) {
            _lastVolPct = volumePct
            _lastMuted = muted
            _audioInit = true
            return
        }
        if (volumePct !== _lastVolPct) {
            _lastVolPct = volumePct
            trigger("audio")
        }
    }

    onMutedChanged: {
        if (!audioReady)
            return
        if (!_audioInit) {
            _lastVolPct = volumePct
            _lastMuted = muted
            _audioInit = true
            return
        }
        if (muted !== _lastMuted) {
            _lastMuted = muted
            trigger("audio")
        }
    }

    Connections {
        target: BrightnessService
        function onPercentChanged() {
            if (!BrightnessService.available)
                return
            if (!osdWindow._brightInit) {
                osdWindow._lastBrightPct = BrightnessService.percent
                osdWindow._brightInit = true
                return
            }
            if (BrightnessService.percent !== osdWindow._lastBrightPct) {
                osdWindow._lastBrightPct = BrightnessService.percent
                osdWindow.trigger("brightness")
            }
        }
    }

    Timer {
        id: hideTimer
        interval: 1500
        onTriggered: osdWindow.shown = false
    }

    readonly property string icon: {
        if (mode === "brightness")
            return "\uf185"
        if (muted || volumePct === 0)
            return "\uf026"
        if (volumePct < 50)
            return "\uf027"
        return "\uf028"
    }

    readonly property color barColor: {
        if (mode === "brightness")
            return Theme.yellow
        if (muted)
            return Theme.red
        return Theme.accent
    }

    readonly property real fillFraction: {
        if (mode === "brightness")
            return Math.max(0, Math.min(1, brightPct / 100))
        if (muted)
            return 0
        return Math.max(0, Math.min(1, volumePct / 100))
    }

    readonly property string valueText: {
        if (mode === "brightness")
            return brightPct + "%"
        if (muted)
            return "Mute"
        return volumePct + "%"
    }

    Rectangle {
        anchors.fill: parent
        radius: 23
        color: Theme.background
        border.color: Theme.border
        border.width: 1

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            spacing: 12

            Text {
                text: osdWindow.icon
                color: osdWindow.barColor
                font.family: Theme.fontFamily
                font.pixelSize: 15
            }

            Rectangle {
                Layout.fillWidth: true
                height: 6
                radius: 3
                color: Theme.surface

                Rectangle {
                    width: parent.width * osdWindow.fillFraction
                    height: parent.height
                    radius: 3
                    color: osdWindow.barColor

                    Behavior on width {
                        NumberAnimation { duration: 100; easing.type: Easing.OutCubic }
                    }
                }
            }

            Text {
                text: osdWindow.valueText
                color: Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize - 1
                font.bold: true
                Layout.preferredWidth: 38
                horizontalAlignment: Text.AlignRight
            }
        }
    }
}
