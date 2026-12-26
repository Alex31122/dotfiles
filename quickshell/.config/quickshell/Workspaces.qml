import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts

Item {
    id: root
    required property var screen

    readonly property var monitor: Hyprland.monitorFor(screen)
    readonly property int activeWorkspaceId: monitor?.activeWorkspace?.id ?? Hyprland.focusedWorkspace?.id ?? -1
    readonly property var workspaceIds: {
        const ids = [1, 2, 3, 4, 5]
        const list = Hyprland.workspaces.values
        for (let i = 0; i < list.length; i++) {
            const id = list[i].id
            if (id > 5 && ids.indexOf(id) === -1)
                ids.push(id)
        }
        ids.sort((a, b) => a - b)
        return ids
    }

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    function isOccupied(wsId) {
        const list = Hyprland.workspaces.values
        for (let i = 0; i < list.length; i++) {
            if (list[i].id === wsId)
                return true
        }
        return false
    }

    RowLayout {
        id: row
        spacing: 4

        Repeater {
            model: root.workspaceIds

            Rectangle {
                required property int modelData
                readonly property int wsId: modelData
                readonly property bool isActive: root.activeWorkspaceId === wsId
                readonly property bool occupied: root.isOccupied(wsId)

                implicitWidth: isActive ? 28 : 22
                implicitHeight: 22
                radius: Theme.radius
                color: isActive ? Theme.accent : (wsMouse.containsMouse ? Theme.surfaceHover : (occupied ? Theme.surface : "transparent"))

                Behavior on implicitWidth {
                    NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
                }
                Behavior on color {
                    ColorAnimation { duration: 150 }
                }

                Text {
                    anchors.centerIn: parent
                    text: parent.wsId
                    color: parent.isActive ? Theme.accentText : (parent.occupied ? Theme.text : Theme.textMuted)
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize - 1
                    font.bold: parent.isActive
                }

                MouseArea {
                    id: wsMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Hyprland.dispatch("hl.dsp.focus({ workspace = " + parent.wsId + " })")
                    onWheel: (wheel) => {
                        if (wheel.angleDelta.y > 0)
                            Hyprland.dispatch("hl.dsp.focus({ workspace = 'e-1' })")
                        else if (wheel.angleDelta.y < 0)
                            Hyprland.dispatch("hl.dsp.focus({ workspace = 'e+1' })")
                    }
                }
            }
        }
    }
}
