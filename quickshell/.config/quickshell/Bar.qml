import Quickshell
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts

Scope {
    id: barScope
    property bool use24Hour: false

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: barWindow
            required property var modelData
            screen: modelData

            anchors {
                top: true
                left: true
                right: true
            }

            implicitHeight: Theme.barHeight
            color: "transparent"

            Rectangle {
                anchors.fill: parent
                color: Theme.background

                // Clic en espacio vacio de la barra cierra cualquier popup abierto
                MouseArea {
                    anchors.fill: parent
                    enabled: networkWidget.menuOpen || notifButton.panelOpen
                    onClicked: {
                        networkWidget.menuOpen = false
                        notifButton.panelOpen = false
                    }
                }

                Rectangle {
                    anchors {
                        left: parent.left
                        right: parent.right
                        bottom: parent.bottom
                    }
                    height: 1
                    color: Theme.border
                }

                // Seccion izquierda: Workspaces + titulo de ventana activa (sin chocar con el reloj)
                RowLayout {
                    anchors {
                        left: parent.left
                        leftMargin: 12
                        verticalCenter: parent.verticalCenter
                    }
                    spacing: 12

                    Workspaces {
                        id: workspacesWidget
                        screen: barWindow.screen
                    }

                    Text {
                        readonly property real availableWidth: Math.max(
                            0,
                            (barWindow.width - clockWidget.width) / 2 - workspacesWidget.implicitWidth - 36
                        )

                        text: Hyprland.activeToplevel?.title ?? ""
                        color: Theme.textMuted
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize - 1
                        elide: Text.ElideRight
                        Layout.maximumWidth: Math.min(360, availableWidth)
                        visible: text.length > 0 && availableWidth >= 40
                    }
                }

                // Seccion central: Reloj
                Clock {
                    id: clockWidget
                    anchors.centerIn: parent
                    use24Hour: barScope.use24Hour
                    onFormatToggled: barScope.use24Hour = !barScope.use24Hour
                }

                // Seccion derecha: Bandeja del sistema, red, audio, bateria y notificaciones
                RowLayout {
                    anchors {
                        right: parent.right
                        rightMargin: 12
                        verticalCenter: parent.verticalCenter
                    }
                    spacing: Theme.spacing

                    SysTray {
                        parentWindow: barWindow
                    }

                    Network {
                        id: networkWidget
                        onMenuOpenChanged: {
                            if (menuOpen) {
                                notifButton.panelOpen = false
                                clockWidget.calendarOpen = false
                            }
                        }
                    }

                    Brightness {}

                    Audio {}

                    Battery {}

                    NotificationButton {
                        id: notifButton
                        onPanelOpenChanged: {
                            if (panelOpen) {
                                networkWidget.menuOpen = false
                                clockWidget.calendarOpen = false
                            }
                        }
                    }
                }
            }
        }
    }
}
