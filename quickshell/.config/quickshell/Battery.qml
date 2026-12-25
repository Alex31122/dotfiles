import Quickshell.Services.UPower
import QtQuick

Rectangle {
    id: root

    readonly property var device: UPower.displayDevice
    readonly property bool available: device !== null && device.ready && device.isLaptopBattery
    readonly property int percent: available ? Math.round(device.percentage * 100) : 0
    readonly property bool charging: available && (
        device.state === UPowerDeviceState.Charging ||
        device.state === UPowerDeviceState.FullyCharged
    )

    readonly property string icon: {
        if (charging) return "\uf0e7"
        if (percent >= 85) return "\uf240"
        if (percent >= 60) return "\uf241"
        if (percent >= 35) return "\uf242"
        if (percent >= 15) return "\uf243"
        return "\uf244"
    }

    readonly property color statusColor: {
        if (charging) return Theme.green
        if (percent <= 15) return Theme.red
        if (percent <= 30) return Theme.yellow
        return Theme.text
    }

    visible: available
    implicitWidth: batText.implicitWidth + 16
    implicitHeight: 24
    radius: Theme.radius
    color: Theme.surface

    Text {
        id: batText
        anchors.centerIn: parent
        text: root.icon + " " + root.percent + "%"
        color: root.statusColor
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize - 1
    }
}
