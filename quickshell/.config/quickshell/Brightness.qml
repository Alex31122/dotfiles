import QtQuick

Rectangle {
    id: root

    readonly property bool ready: BrightnessService.available
    readonly property int percent: BrightnessService.percent
    readonly property string icon: "\uf185"

    visible: ready
    implicitWidth: brightText.implicitWidth + 16
    implicitHeight: 24
    radius: Theme.radius
    color: brightMouse.containsMouse ? Theme.surfaceHover : Theme.surface

    Behavior on color {
        ColorAnimation { duration: 150 }
    }

    Text {
        id: brightText
        anchors.centerIn: parent
        text: root.icon + " " + root.percent + "%"
        color: root.percent <= 15 ? Theme.textMuted : Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize - 1
    }

    MouseArea {
        id: brightMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onClicked: BrightnessService.toggleDim()

        onWheel: (wheel) => {
            if (!root.ready) return
            const delta = wheel.angleDelta.y > 0 ? 5 : -5
            BrightnessService.step(delta)
        }
    }
}
