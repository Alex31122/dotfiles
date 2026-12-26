import Quickshell
import Quickshell.Bluetooth
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    property alias menuOpen: btPopup.visible
    property double _lastClosedAt: 0

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool available: adapter !== null
    readonly property bool enabled: available && adapter.enabled

    readonly property var connectedDevices: {
        const list = Bluetooth.devices.values
        const out = []
        for (let i = 0; i < list.length; i++) {
            if (list[i] && list[i].connected)
                out.push(list[i])
        }
        return out
    }

    readonly property var sortedDevices: {
        const list = Bluetooth.devices.values
        const filtered = []
        for (let i = 0; i < list.length; i++) {
            const d = list[i]
            if (!d) continue
            const displayName = d.name || d.deviceName || ""
            // Show paired/connected devices, or discovered devices with a readable name
            if (d.connected || d.paired || (displayName.length > 0 && displayName !== d.address))
                filtered.push(d)
        }
        filtered.sort((a, b) => {
            if (a.connected !== b.connected) return a.connected ? -1 : 1
            if (a.paired !== b.paired) return a.paired ? -1 : 1
            const na = (a.name || a.deviceName || a.address || "").toLowerCase()
            const nb = (b.name || b.deviceName || b.address || "").toLowerCase()
            return na < nb ? -1 : (na > nb ? 1 : 0)
        })
        return filtered
    }

    readonly property string barLabel: {
        if (!enabled)
            return "\uf293"
        if (connectedDevices.length === 1)
            return "\uf293 " + (connectedDevices[0].name || connectedDevices[0].deviceName || "BT")
        if (connectedDevices.length > 1)
            return "\uf293 " + connectedDevices.length
        return "\uf293"
    }

    readonly property color statusColor: {
        if (!enabled)
            return Theme.textMuted
        if (connectedDevices.length > 0)
            return Theme.accent
        return Theme.text
    }

    onMenuOpenChanged: {
        if (!menuOpen && adapter && adapter.discovering)
            adapter.discovering = false
    }

    visible: available

    TextMetrics {
        id: labelMetrics
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize - 1
        text: root.barLabel
    }

    implicitWidth: Math.min(Math.ceil(labelMetrics.advanceWidth) + 16, 140)
    implicitHeight: 24
    radius: Theme.radius
    color: (btMouse.containsMouse || menuOpen) ? Theme.surfaceHover : Theme.surface

    Behavior on color {
        ColorAnimation { duration: 150 }
    }

    Text {
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.barLabel
        color: root.statusColor
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize - 1
        elide: Text.ElideRight
    }

    MouseArea {
        id: btMouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor

        onClicked: (mouse) => {
            if (mouse.button === Qt.RightButton) {
                if (root.adapter)
                    root.adapter.enabled = !root.adapter.enabled
            } else {
                if (!root.menuOpen && Date.now() - root._lastClosedAt < 200)
                    return
                root.menuOpen = !root.menuOpen
            }
        }
    }

    PopupWindow {
        id: btPopup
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

        implicitWidth: 270
        implicitHeight: Math.min(popupContent.implicitHeight + 24, 380)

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
                    id: popupContent
                    anchors {
                        left: parent.left
                        right: parent.right
                        top: parent.top
                        margins: 12
                    }
                    spacing: 10

                    // Header: Title + Scan + Power toggle
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Text {
                            text: "\uf293  Bluetooth"
                            color: Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize
                            font.bold: true
                            Layout.fillWidth: true
                        }

                        Rectangle {
                            visible: root.enabled
                            implicitWidth: scanLabel.implicitWidth + 12
                            implicitHeight: 22
                            radius: Theme.radius
                            color: root.adapter?.discovering ? Theme.surfaceHover : Theme.surface
                            border.color: root.adapter?.discovering ? Theme.accent : "transparent"
                            border.width: root.adapter?.discovering ? 1 : 0

                            Text {
                                id: scanLabel
                                anchors.centerIn: parent
                                text: root.adapter?.discovering ? "Scanning" : "Scan"
                                color: root.adapter?.discovering ? Theme.accent : Theme.textMuted
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 2
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (root.adapter)
                                        root.adapter.discovering = !root.adapter.discovering
                                }
                            }
                        }

                        Rectangle {
                            implicitWidth: powerLabel.implicitWidth + 12
                            implicitHeight: 22
                            radius: Theme.radius
                            color: root.enabled ? Theme.accent : Theme.surface

                            Text {
                                id: powerLabel
                                anchors.centerIn: parent
                                text: root.enabled ? "ON" : "OFF"
                                color: root.enabled ? Theme.accentText : Theme.textMuted
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 2
                                font.bold: true
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (root.adapter)
                                        root.adapter.enabled = !root.adapter.enabled
                                }
                            }
                        }
                    }

                    // Device list
                    Flickable {
                        visible: root.enabled
                        Layout.fillWidth: true
                        implicitHeight: root.sortedDevices.length > 0 ? Math.min(deviceList.implicitHeight, 260) : 44
                        contentHeight: deviceList.implicitHeight
                        clip: true

                        ColumnLayout {
                            id: deviceList
                            width: parent.width
                            spacing: 4

                            Repeater {
                                model: root.sortedDevices

                                Rectangle {
                                    id: devItem
                                    required property var modelData
                                    readonly property bool busy: modelData.pairing
                                        || modelData.state === BluetoothDeviceState.Connecting
                                        || modelData.state === BluetoothDeviceState.Disconnecting

                                    Layout.fillWidth: true
                                    implicitHeight: 34
                                    radius: Theme.radius
                                    color: modelData.connected
                                        ? Theme.surface
                                        : (devMouse.containsMouse ? Theme.surfaceHover : "transparent")
                                    border.color: modelData.connected ? Theme.accent : "transparent"
                                    border.width: modelData.connected ? 1 : 0

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 8
                                        anchors.rightMargin: 8
                                        spacing: 6

                                        Text {
                                            text: devItem.modelData.connected ? "\uf00c" : "\uf293"
                                            color: devItem.modelData.connected
                                                ? Theme.green
                                                : (devItem.busy ? Theme.yellow : Theme.textMuted)
                                            font.family: Theme.fontFamily
                                            font.pixelSize: Theme.fontSize - 1
                                        }

                                        Text {
                                            text: devItem.modelData.name || devItem.modelData.deviceName || devItem.modelData.address
                                            color: Theme.text
                                            font.family: Theme.fontFamily
                                            font.pixelSize: Theme.fontSize - 1
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }

                                        Text {
                                            visible: devItem.modelData.connected && devItem.modelData.batteryAvailable
                                            text: Math.round((devItem.modelData.battery ?? 0) * 100) + "%"
                                            color: Theme.green
                                            font.family: Theme.fontFamily
                                            font.pixelSize: Theme.fontSize - 2
                                        }

                                        Text {
                                            visible: !devItem.modelData.connected
                                            text: devItem.busy ? "..." : (devItem.modelData.paired ? "Paired" : "Pair")
                                            color: devItem.busy ? Theme.yellow : Theme.textMuted
                                            font.family: Theme.fontFamily
                                            font.pixelSize: Theme.fontSize - 2
                                        }
                                    }

                                    MouseArea {
                                        id: devMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            const d = devItem.modelData
                                            if (d.connected) {
                                                d.disconnect()
                                            } else if (d.paired) {
                                                d.connect()
                                            } else {
                                                d.trusted = true
                                                d.pair()
                                            }
                                        }
                                    }
                                }
                            }

                            Text {
                                visible: root.sortedDevices.length === 0
                                text: root.adapter?.discovering ? "Scanning for devices..." : "No devices found"
                                color: Theme.textMuted
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 1
                                Layout.alignment: Qt.AlignHCenter
                                Layout.topMargin: 10
                            }
                        }
                    }

                    Text {
                        visible: !root.enabled
                        text: "Bluetooth is turned off"
                        color: Theme.textMuted
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize - 1
                        Layout.alignment: Qt.AlignHCenter
                        Layout.topMargin: 6
                        Layout.bottomMargin: 6
                    }
                }
            }
        }
    }
}
