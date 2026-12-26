import Quickshell
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    property alias menuOpen: powerPopup.visible
    property double _lastClosedAt: 0
    property string pendingAction: ""

    onMenuOpenChanged: {
        if (!menuOpen)
            pendingAction = ""
    }

    function runAction(id, needsConfirm, cmd) {
        if (needsConfirm && root.pendingAction !== id) {
            root.pendingAction = id
            return
        }
        root.pendingAction = ""
        root.menuOpen = false
        Quickshell.execDetached(cmd)
    }

    implicitWidth: 26
    implicitHeight: 24
    radius: Theme.radius
    color: (powerMouse.containsMouse || menuOpen) ? Theme.surfaceHover : Theme.surface

    Behavior on color {
        ColorAnimation { duration: 150 }
    }

    Text {
        anchors.centerIn: parent
        text: "\uf011"
        color: (powerMouse.containsMouse || root.menuOpen) ? Theme.red : Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize - 1
    }

    MouseArea {
        id: powerMouse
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
        id: powerPopup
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

        implicitWidth: 190
        implicitHeight: popupBody.implicitHeight + 24

        FocusScope {
            anchors.fill: parent
            focus: root.menuOpen
            Keys.onEscapePressed: {
                if (root.pendingAction.length > 0)
                    root.pendingAction = ""
                else
                    root.menuOpen = false
            }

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
                    spacing: 6

                    Text {
                        text: "\uf011  Session"
                        color: Theme.text
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize
                        font.bold: true
                        Layout.bottomMargin: 4
                    }

                    Repeater {
                        model: [
                            { id: "lock", label: "Lock", icon: "\uf023", accent: Theme.accent, confirm: false, cmd: ["hyprlock"] },
                            { id: "suspend", label: "Suspend", icon: "\uf186", accent: Theme.yellow, confirm: false, cmd: ["systemctl", "suspend"] },
                            { id: "logout", label: "Logout", icon: "\uf08b", accent: Theme.text, confirm: true, cmd: ["sh", "-c", "hyprctl dispatch 'hl.dsp.exit()' || loginctl terminate-session \"$XDG_SESSION_ID\""] },
                            { id: "reboot", label: "Reboot", icon: "\uf01e", accent: Theme.yellow, confirm: true, cmd: ["systemctl", "reboot"] },
                            { id: "shutdown", label: "Shutdown", icon: "\uf011", accent: Theme.red, confirm: true, cmd: ["systemctl", "poweroff"] }
                        ]

                        Rectangle {
                            id: btn
                            required property var modelData
                            readonly property bool confirming: root.pendingAction === modelData.id

                            Layout.fillWidth: true
                            implicitHeight: 30
                            radius: Theme.radius
                            color: confirming
                                ? Theme.red
                                : (btnMouse.containsMouse ? Theme.surfaceHover : Theme.surface)

                            Behavior on color {
                                ColorAnimation { duration: 120 }
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 10
                                spacing: 10

                                Text {
                                    text: btn.modelData.icon
                                    color: btn.confirming ? Theme.accentText : btn.modelData.accent
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSize - 1
                                }

                                Text {
                                    text: btn.confirming ? ("Confirm " + btn.modelData.label + "?") : btn.modelData.label
                                    color: btn.confirming ? Theme.accentText : Theme.text
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSize - 1
                                    font.bold: btn.confirming
                                    Layout.fillWidth: true
                                }
                            }

                            MouseArea {
                                id: btnMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.runAction(btn.modelData.id, btn.modelData.confirm, btn.modelData.cmd)
                            }
                        }
                    }
                }
            }
        }
    }
}
