pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property int cpuPercent: 0
    property int memPercent: 0
    property real memUsedGb: 0
    property real memTotalGb: 0
    property int tempC: 0
    property bool hasTemp: false

    property double _prevTotal: 0
    property double _prevIdle: 0

    function parseStat(content) {
        if (!content)
            return
        const firstLine = content.split("\n")[0]
        if (!firstLine || !firstLine.startsWith("cpu "))
            return
        const parts = firstLine.trim().split(/\s+/)
        if (parts.length < 5)
            return
        let total = 0
        for (let i = 1; i < parts.length; i++) {
            const v = Number(parts[i])
            if (!isNaN(v))
                total += v
        }
        const idle = (Number(parts[4]) || 0) + (Number(parts[5]) || 0)
        if (root._prevTotal > 0) {
            const dTotal = total - root._prevTotal
            const dIdle = idle - root._prevIdle
            if (dTotal > 0) {
                root.cpuPercent = Math.max(0, Math.min(100, Math.round(((dTotal - dIdle) / dTotal) * 100)))
            }
        }
        root._prevTotal = total
        root._prevIdle = idle
    }

    function parseMem(content) {
        if (!content)
            return
        let totalKb = 0
        let availKb = 0
        const lines = content.split("\n")
        for (let i = 0; i < lines.length; i++) {
            const line = lines[i]
            if (line.startsWith("MemTotal:"))
                totalKb = Number(line.replace(/[^0-9]/g, ""))
            else if (line.startsWith("MemAvailable:"))
                availKb = Number(line.replace(/[^0-9]/g, ""))
            if (totalKb > 0 && availKb > 0)
                break
        }
        if (totalKb > 0) {
            const usedKb = Math.max(0, totalKb - availKb)
            root.memPercent = Math.max(0, Math.min(100, Math.round((usedKb / totalKb) * 100)))
            root.memUsedGb = Math.round((usedKb / (1024 * 1024)) * 10) / 10
            root.memTotalGb = Math.round((totalKb / (1024 * 1024)) * 10) / 10
        }
    }

    function parseTemp(content) {
        if (!content)
            return
        const milli = Number(content.trim())
        if (!isNaN(milli) && milli > 0) {
            root.tempC = Math.round(milli / 1000)
            root.hasTemp = true
        }
    }

    FileView {
        id: statFile
        path: "/proc/stat"
        preload: true
        onLoaded: root.parseStat(text())
    }

    FileView {
        id: memFile
        path: "/proc/meminfo"
        preload: true
        onLoaded: root.parseMem(text())
    }

    FileView {
        id: tempFile
        path: ""
        preload: true
        printErrors: false
        onLoaded: root.parseTemp(text())
    }

    // Discover the CPU package thermal zone once on startup
    Process {
        command: [
            "sh", "-c",
            "for z in /sys/class/thermal/thermal_zone*; do t=$(cat \"$z/type\" 2>/dev/null); case \"$t\" in x86_pkg_temp|k10temp|TCPU|coretemp) echo \"$z/temp\"; exit 0;; esac; done"
        ]
        running: true
        stdout: SplitParser {
            onRead: (data) => {
                const p = data.trim()
                if (p.length > 0 && tempFile.path.length === 0)
                    tempFile.path = p
            }
        }
    }

    Timer {
        interval: 2500
        running: true
        repeat: true
        onTriggered: {
            statFile.reload()
            memFile.reload()
            if (tempFile.path.length > 0)
                tempFile.reload()
        }
    }
}
