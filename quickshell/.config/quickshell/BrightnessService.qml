pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property bool available: false
    property int percent: 0
    property int _savedPercent: 50
    property int _pendingPercent: -1

    function parseLine(line) {
        const trimmed = line.trim()
        if (trimmed.length === 0)
            return
        // Format: device,class,current,percent%,max
        const parts = trimmed.split(",")
        if (parts.length < 5)
            return
        const cur = Number(parts[2])
        const max = Number(parts[4])
        if (!isNaN(cur) && !isNaN(max) && max > 0) {
            root.percent = Math.max(0, Math.min(100, Math.round((cur / max) * 100)))
            root.available = true
        }
    }

    function refresh() {
        if (!readProc.running && !setProc.running)
            readProc.running = true
    }

    function setPercent(target) {
        if (!root.available)
            return
        const clamped = Math.max(5, Math.min(100, Math.round(target)))
        root.percent = clamped
        if (setProc.running) {
            root._pendingPercent = clamped
            return
        }
        setProc.command = ["brightnessctl", "-m", "set", clamped + "%"]
        setProc.running = true
    }

    function step(delta) {
        setPercent(root.percent + delta)
    }

    function toggleDim() {
        if (!root.available)
            return
        if (root.percent <= 15) {
            setPercent(root._savedPercent > 15 ? root._savedPercent : 50)
        } else {
            root._savedPercent = root.percent
            setPercent(10)
        }
    }

    Process {
        id: readProc
        command: ["brightnessctl", "-m", "info"]
        running: true
        stdout: SplitParser {
            onRead: (data) => root.parseLine(data)
        }
    }

    Process {
        id: setProc
        stdout: SplitParser {
            onRead: (data) => {
                if (root._pendingPercent < 0)
                    root.parseLine(data)
            }
        }
        onExited: {
            if (root._pendingPercent >= 0) {
                const next = root._pendingPercent
                root._pendingPercent = -1
                setProc.command = ["brightnessctl", "-m", "set", next + "%"]
                setProc.running = true
            }
        }
    }

    // Listen for external brightness changes (e.g. laptop Fn keys)
    Process {
        id: monitorProc
        command: ["udevadm", "monitor", "--kernel", "--subsystem-match=backlight"]
        running: true
        stdout: SplitParser {
            onRead: (data) => {
                if (data.indexOf("backlight") !== -1)
                    root.refresh()
            }
        }
    }

    // Gentle fallback sync in case a driver skips udev events
    Timer {
        interval: 3000
        running: root.available
        repeat: true
        onTriggered: root.refresh()
    }
}
