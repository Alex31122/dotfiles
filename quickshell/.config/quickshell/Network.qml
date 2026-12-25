import Quickshell
import Quickshell.Networking
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    property alias menuOpen: popup.visible
    property double _lastClosedAt: 0
    property var passwordNetwork: null
    property string passwordError: ""

    // Detecta dispositivos de red (prefiere un Ethernet conectado si hay multiples interfaces)
    readonly property var wiredDevice: {
        const list = Networking.devices.values
        let fallback = null
        for (let i = 0; i < list.length; i++) {
            if (list[i].type === DeviceType.Wired) {
                if (list[i].connected)
                    return list[i]
                if (!fallback)
                    fallback = list[i]
            }
        }
        return fallback
    }

    readonly property var wifiDevice: {
        const list = Networking.devices.values
        let fallback = null
        for (let i = 0; i < list.length; i++) {
            if (list[i].type === DeviceType.Wifi) {
                if (list[i].connected)
                    return list[i]
                if (!fallback)
                    fallback = list[i]
            }
        }
        return fallback
    }

    readonly property bool wiredConnected: wiredDevice !== null && wiredDevice.connected
    readonly property bool wifiConnected: wifiDevice !== null && wifiDevice.connected

    readonly property var activeWifi: {
        if (!wifiDevice) return null
        const nets = wifiDevice.networks.values
        for (let i = 0; i < nets.length; i++) {
            if (nets[i].connected)
                return nets[i]
        }
        return null
    }

    readonly property var sortedWifiNetworks: {
        if (!wifiDevice) return []
        const nets = wifiDevice.networks.values.slice()
        const seen = {}
        const unique = []
        for (let i = 0; i < nets.length; i++) {
            const n = nets[i]
            if (!n || !n.name || n.name.length === 0) continue
            if (!seen[n.name] || n.connected || n.signalStrength > seen[n.name].signalStrength) {
                seen[n.name] = n
            }
        }
        for (const key in seen) {
            unique.push(seen[key])
        }
        unique.sort((a, b) => {
            if (a.connected !== b.connected) return a.connected ? -1 : 1
            return (b.signalStrength ?? 0) - (a.signalStrength ?? 0)
        })
        return unique
    }

    readonly property string icon: {
        if (wiredConnected) return "\uf0ac"
        if (!Networking.wifiEnabled) return "\uf1eb"
        if (wifiConnected) return "\uf1eb"
        return "\uf071"
    }

    readonly property string label: {
        if (wiredConnected) return "Ethernet"
        if (!Networking.wifiEnabled) return "Wi-Fi Off"
        if (activeWifi) return activeWifi.name
        if (wifiConnected) return "Wi-Fi"
        return "Offline"
    }

    readonly property color statusColor: {
        if (wiredConnected || wifiConnected) return Theme.text
        return Theme.textMuted
    }

    function isSecured(net) {
        return net !== null && net !== undefined
            && net.security !== WifiSecurityType.Open
            && net.security !== WifiSecurityType.Owe
    }

    function syncScanner() {
        if (root.wifiDevice)
            root.wifiDevice.scannerEnabled = root.menuOpen && Networking.wifiEnabled
    }

    function submitPassword() {
        if (!root.passwordNetwork)
            return
        const psk = passwordInput.text
        if (psk.length === 0) {
            root.passwordError = "Enter a password"
            return
        }
        root.passwordError = ""
        root.passwordNetwork.connectWithPsk(psk)
        passwordInput.text = ""
        root.passwordNetwork = null
    }

    onMenuOpenChanged: {
        syncScanner()
        if (!menuOpen) {
            root.passwordNetwork = null
            root.passwordError = ""
            passwordInput.text = ""
        }
    }

    onWifiDeviceChanged: syncScanner()

    Connections {
        target: Networking
        function onWifiEnabledChanged() {
            root.syncScanner()
            if (!Networking.wifiEnabled) {
                root.passwordNetwork = null
                root.passwordError = ""
                passwordInput.text = ""
            }
        }
    }

    TextMetrics {
        id: labelMetrics
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize - 1
        text: root.icon + " " + root.label
    }

    implicitWidth: Math.min(Math.ceil(labelMetrics.advanceWidth) + 18, 170)
    implicitHeight: 24
    radius: Theme.radius
    color: (netMouse.containsMouse || menuOpen) ? Theme.surfaceHover : Theme.surface

    Behavior on color {
        ColorAnimation { duration: 150 }
    }

    Text {
        id: netText
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.icon + " " + root.label
        color: root.statusColor
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize - 1
        elide: Text.ElideRight
    }

    MouseArea {
        id: netMouse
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
        id: popup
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
            Keys.onEscapePressed: {
                if (root.passwordNetwork) {
                    root.passwordNetwork = null
                    root.passwordError = ""
                    passwordInput.text = ""
                } else {
                    root.menuOpen = false
                }
            }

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

                    // Encabezado + interruptor Wi-Fi
                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: "\uf0ac  Network"
                            color: Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize
                            font.bold: true
                            Layout.fillWidth: true
                        }

                        Rectangle {
                            visible: root.wifiDevice !== null
                            implicitWidth: wifiToggleText.implicitWidth + 14
                            implicitHeight: 22
                            radius: Theme.radius
                            color: Networking.wifiEnabled ? Theme.accent : Theme.surface

                            Text {
                                id: wifiToggleText
                                anchors.centerIn: parent
                                text: Networking.wifiEnabled ? "Wi-Fi ON" : "Wi-Fi OFF"
                                color: Networking.wifiEnabled ? Theme.accentText : Theme.textMuted
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 2
                                font.bold: true
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
                            }
                        }
                    }

                    // Estado de cable Ethernet si existe
                    Rectangle {
                        visible: root.wiredConnected
                        Layout.fillWidth: true
                        implicitHeight: 32
                        radius: Theme.radius
                        color: Theme.surface

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10

                            Text {
                                text: "\uf0ac  Ethernet connected"
                                color: Theme.green
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 1
                                Layout.fillWidth: true
                            }
                        }
                    }

                    // Prompt de contrasena para redes Wi-Fi seguras no guardadas
                    Rectangle {
                        visible: root.passwordNetwork !== null && Networking.wifiEnabled
                        Layout.fillWidth: true
                        implicitHeight: pskColumn.implicitHeight + 16
                        radius: Theme.radius
                        color: Theme.surface
                        border.color: Theme.accent
                        border.width: 1

                        ColumnLayout {
                            id: pskColumn
                            anchors {
                                left: parent.left
                                right: parent.right
                                top: parent.top
                                margins: 8
                            }
                            spacing: 6

                            Text {
                                text: root.passwordNetwork ? ("\uf023  " + root.passwordNetwork.name) : ""
                                color: Theme.text
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 1
                                font.bold: true
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: 26
                                radius: Theme.radius - 2
                                color: Theme.background
                                border.color: passwordInput.activeFocus ? Theme.accent : Theme.border
                                border.width: 1

                                TextInput {
                                    id: passwordInput
                                    anchors.fill: parent
                                    anchors.leftMargin: 8
                                    anchors.rightMargin: 8
                                    verticalAlignment: TextInput.AlignVCenter
                                    color: Theme.text
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSize - 1
                                    echoMode: TextInput.Password
                                    clip: true
                                    onAccepted: root.submitPassword()
                                }

                                Text {
                                    anchors.fill: parent
                                    anchors.leftMargin: 8
                                    anchors.rightMargin: 8
                                    verticalAlignment: Text.AlignVCenter
                                    visible: passwordInput.text.length === 0
                                    text: "Password..."
                                    color: Theme.textMuted
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSize - 2
                                }
                            }

                            Text {
                                visible: root.passwordError.length > 0
                                text: root.passwordError
                                color: Theme.red
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 2
                                Layout.fillWidth: true
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                Rectangle {
                                    Layout.fillWidth: true
                                    implicitHeight: 22
                                    radius: Theme.radius - 2
                                    color: cancelPskMouse.containsMouse ? Theme.surfaceHover : Theme.background

                                    Text {
                                        anchors.centerIn: parent
                                        text: "Cancel"
                                        color: Theme.textMuted
                                        font.family: Theme.fontFamily
                                        font.pixelSize: Theme.fontSize - 2
                                    }

                                    MouseArea {
                                        id: cancelPskMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            root.passwordNetwork = null
                                            root.passwordError = ""
                                            passwordInput.text = ""
                                        }
                                    }
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    implicitHeight: 22
                                    radius: Theme.radius - 2
                                    color: Theme.accent

                                    Text {
                                        anchors.centerIn: parent
                                        text: "Connect"
                                        color: Theme.accentText
                                        font.family: Theme.fontFamily
                                        font.pixelSize: Theme.fontSize - 2
                                        font.bold: true
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.submitPassword()
                                    }
                                }
                            }
                        }
                    }

                    // Lista de redes Wi-Fi
                    Flickable {
                        visible: root.wifiDevice !== null && Networking.wifiEnabled
                        Layout.fillWidth: true
                        implicitHeight: Math.min(wifiList.implicitHeight, 220)
                        contentHeight: wifiList.implicitHeight
                        clip: true

                        ColumnLayout {
                            id: wifiList
                            width: parent.width
                            spacing: 4

                            Repeater {
                                model: root.sortedWifiNetworks

                                Rectangle {
                                    id: netItem
                                    required property var modelData
                                    readonly property int signalPct: Math.round((modelData.signalStrength ?? 0) * 100)
                                    readonly property bool secured: root.isSecured(modelData)

                                    Layout.fillWidth: true
                                    implicitHeight: 32
                                    radius: Theme.radius
                                    color: modelData.connected
                                        ? Theme.surface
                                        : (itemMouse.containsMouse ? Theme.surfaceHover : "transparent")
                                    border.color: modelData.connected ? Theme.accent : "transparent"
                                    border.width: modelData.connected ? 1 : 0

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 8
                                        anchors.rightMargin: 8
                                        spacing: 6

                                        Text {
                                            text: netItem.modelData.connected ? "\uf00c" : "\uf1eb"
                                            color: netItem.modelData.connected
                                                ? Theme.green
                                                : (netItem.modelData.stateChanging ? Theme.yellow : Theme.textMuted)
                                            font.family: Theme.fontFamily
                                            font.pixelSize: Theme.fontSize - 1
                                        }

                                        Text {
                                            text: netItem.modelData.name
                                            color: Theme.text
                                            font.family: Theme.fontFamily
                                            font.pixelSize: Theme.fontSize - 1
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }

                                        Text {
                                            visible: netItem.secured
                                            text: "\uf023"
                                            color: netItem.modelData.known ? Theme.textMuted : Theme.yellow
                                            font.family: Theme.fontFamily
                                            font.pixelSize: Theme.fontSize - 3
                                        }

                                        Text {
                                            text: netItem.signalPct + "%"
                                            color: Theme.textMuted
                                            font.family: Theme.fontFamily
                                            font.pixelSize: Theme.fontSize - 2
                                        }
                                    }

                                    Connections {
                                        target: netItem.modelData
                                        function onConnectionFailed(reason) {
                                            if (reason === ConnectionFailReason.NoSecrets || reason === ConnectionFailReason.WifiAuthTimeout) {
                                                root.passwordNetwork = netItem.modelData
                                                root.passwordError = "Password required or incorrect"
                                                passwordInput.text = ""
                                                Qt.callLater(() => passwordInput.forceActiveFocus())
                                            }
                                        }
                                    }

                                    MouseArea {
                                        id: itemMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            if (netItem.modelData.connected) {
                                                netItem.modelData.disconnect()
                                            } else if (netItem.secured && !netItem.modelData.known) {
                                                root.passwordNetwork = netItem.modelData
                                                root.passwordError = ""
                                                passwordInput.text = ""
                                                Qt.callLater(() => passwordInput.forceActiveFocus())
                                            } else {
                                                netItem.modelData.connect()
                                            }
                                        }
                                    }
                                }
                            }

                            Text {
                                visible: root.sortedWifiNetworks.length === 0
                                text: "Scanning networks..."
                                color: Theme.textMuted
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 1
                                Layout.alignment: Qt.AlignHCenter
                                Layout.topMargin: 8
                                Layout.bottomMargin: 8
                            }
                        }
                    }

                    Text {
                        visible: root.wifiDevice === null && !root.wiredConnected
                        text: "No active network adapters"
                        color: Theme.textMuted
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize - 1
                    }
                }
            }
        }
    }
}
