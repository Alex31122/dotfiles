import Quickshell
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    property alias menuOpen: statsPopup.visible
    property double _lastClosedAt: 0

    readonly property int cpu: SystemStatsService.cpuPercent
    readonly property int mem: SystemStatsService.memPercent
    readonly property int temp: SystemStatsService.tempC
    readonly property bool hasTemp: SystemStatsService.hasTemp

    function levelColor(pct) {
        if (pct >= 90) return Theme.red
        if (pct >= 75) return Theme.yellow
        return Theme.text
    }

    function tempColor(c) {
        if (c >= 85) return Theme.red
        if (c >= 70) return Theme.yellow
        return Theme.accent
    }

    implicitWidth: statsRow.implicitWidth + 16
    implicitHeight: 24
    radius: Theme.radius
    color: (statsMouse.containsMouse || menuOpen) ? Theme.surfaceHover : Theme.surface

    Behavior on color {
        ColorAnimation { duration: 150 }
    }

    RowLayout {
        id: statsRow
        anchors.centerIn: parent
        spacing: 8

        Text {
            text: "\uf2db " + root.cpu + "%"
            color: root.levelColor(root.cpu)
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize - 1
        }

        Text {
            text: "\uf0a0 " + root.mem + "%"
            color: root.levelColor(root.mem)
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize - 1
        }
    }

    MouseArea {
        id: statsMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (!root.menuOpen && Date.now() - root._lastClosedAt < 200)
                return
            root.menuOpen = !root.menuOpen
        }
    }

    PopupWindow {
        id: statsPopup
        visible: false
        grabFocus: true
        color: "transparent"

        onVisibleChanged: {
            if (!visible)
                root._lastClosedAt = Date.now()
        }

        anchor.item: root
        anchor.edges: Edges.Bottom | Edges.Right
        anchor.gravity: Edges.Bottom | Edges.Left
        anchor.margins.top: 6

        implicitWidth: 230
        implicitHeight: popupBody.implicitHeight + 24

        FocusScope {
            anchors.fill: parent
            focus: root.menuOpen
            Keys.onEscapePressed: root.menuOpen = false

            Rectangle {
                anchors.fill: parent
                radius: Theme.radius + 2
                color: Theme.background
                border.color: Theme.border
                border.width: 1

                ColumnLayout {
                    id: popupBody
                    anchors {
                        left: parent.left
                        right: parent.right
                        top: parent.top
                        margins: 12
                    }
                    spacing: 10

                    Text {
                        text: "\uf2db  System Monitor"
                        color: Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize
                        font.bold: true
                    }

                    // CPU
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "CPU"
                                color: Theme.textMuted
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 2
                                Layout.fillWidth: true
                            }
                            Text {
                                text: root.cpu + "%"
                                color: root.levelColor(root.cpu)
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 2
                                font.bold: true
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            height: 6
                            radius: 3
                            color: Theme.surface

                            Rectangle {
                                width: parent.width * (root.cpu / 100)
                                height: parent.height
                                radius: 3
                                color: root.cpu >= 90 ? Theme.red : (root.cpu >= 75 ? Theme.yellow : Theme.accent)
                                Behavior on width { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                            }
                        }
                    }

                    // RAM
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "Memory"
                                color: Theme.textMuted
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 2
                                Layout.fillWidth: true
                            }
                            Text {
                                text: SystemStatsService.memUsedGb.toFixed(1) + " / " + SystemStatsService.memTotalGb.toFixed(1) + " GB"
                                color: root.levelColor(root.mem)
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 2
                                font.bold: true
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            height: 6
                            radius: 3
                            color: Theme.surface

                            Rectangle {
                                width: parent.width * (root.mem / 100)
                                height: parent.height
                                radius: 3
                                color: root.mem >= 90 ? Theme.red : (root.mem >= 75 ? Theme.yellow : Theme.green)
                                Behavior on width { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                            }
                        }
                    }

                    // Temperature (if detected)
                    ColumnLayout {
                        visible: root.hasTemp
                        Layout.fillWidth: true
                        spacing: 4

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: "\uf2c9  CPU Temp"
                                color: Theme.textMuted
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 2
                                Layout.fillWidth: true
                            }
                            Text {
                                text: root.temp + "°C"
                                color: root.tempColor(root.temp)
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 2
                                font.bold: true
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            height: 6
                            radius: 3
                            color: Theme.surface

                            Rectangle {
                                width: parent.width * Math.max(0, Math.min(1, root.temp / 100))
                                height: parent.height
                                radius: 3
                                color: root.tempColor(root.temp)
                                Behavior on width { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                            }
                        }
                    }
                }
            }
        }
    }
}
