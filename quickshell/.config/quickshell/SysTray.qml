import Quickshell.Services.SystemTray
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    required property var parentWindow

    visible: SystemTray.items.values.length > 0
    implicitWidth: trayRow.implicitWidth + 12
    implicitHeight: 24
    radius: Theme.radius
    color: Theme.surface

    RowLayout {
        id: trayRow
        anchors.centerIn: parent
        spacing: 6

        Repeater {
            model: SystemTray.items

            Item {
                id: trayItem
                required property var modelData

                implicitWidth: 18
                implicitHeight: 18

                IconImage {
                    anchors.centerIn: parent
                    source: trayItem.modelData.icon
                    implicitSize: 16
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    cursorShape: Qt.PointingHandCursor

                    onClicked: (mouse) => {
                        if (mouse.button === Qt.LeftButton) {
                            if (trayItem.modelData.onlyMenu) {
                                const pos = trayItem.mapToItem(null, 0, trayItem.height)
                                trayItem.modelData.display(root.parentWindow, pos.x, pos.y)
                            } else {
                                trayItem.modelData.activate()
                            }
                        } else if (mouse.button === Qt.RightButton) {
                            if (trayItem.modelData.hasMenu) {
                                const pos = trayItem.mapToItem(null, 0, trayItem.height)
                                trayItem.modelData.display(root.parentWindow, pos.x, pos.y)
                            } else {
                                trayItem.modelData.secondaryActivate()
                            }
                        } else if (mouse.button === Qt.MiddleButton) {
                            trayItem.modelData.secondaryActivate()
                        }
                    }
                }
            }
        }
    }
}
