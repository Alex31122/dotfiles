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

            function closeOtherPopups(exceptWidget) {
                if (exceptWidget !== mediaWidget) mediaWidget.menuOpen = false
                if (exceptWidget !== statsWidget) statsWidget.menuOpen = false
                if (exceptWidget !== bluetoothWidget) bluetoothWidget.menuOpen = false
                if (exceptWidget !== networkWidget) networkWidget.menuOpen = false
                if (exceptWidget !== notifButton) notifButton.panelOpen = false
                if (exceptWidget !== powerWidget) powerWidget.menuOpen = false
                clockWidget.calendarOpen = false
            }

            readonly property bool anyPopupOpen: mediaWidget.menuOpen
                || statsWidget.menuOpen
                || bluetoothWidget.menuOpen
                || networkWidget.menuOpen
                || notifButton.panelOpen
                || powerWidget.menuOpen

            Rectangle {
                anchors.fill: parent
                color: Theme.background

                // Clicking empty space on the bar closes any open popup
                MouseArea {
                    anchors.fill: parent
                    enabled: barWindow.anyPopupOpen
                    onClicked: barWindow.closeOtherPopups(null)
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

                // Left section: Workspaces + Media + Active window title
                RowLayout {
                    anchors {
                        left: parent.left
                        leftMargin: 12
                        verticalCenter: parent.verticalCenter
                    }
                    spacing: 10

                    Workspaces {
                        id: workspacesWidget
                        screen: barWindow.screen
                    }

                    Media {
                        id: mediaWidget
                        onMenuOpenChanged: {
                            if (menuOpen)
                                barWindow.closeOtherPopups(mediaWidget)
                        }
                    }

                    Text {
                        readonly property real mediaReserved: mediaWidget.visible ? (mediaWidget.implicitWidth + 10) : 0
                        readonly property real availableWidth: Math.max(
                            0,
                            (barWindow.width - clockWidget.width) / 2 - workspacesWidget.implicitWidth - mediaReserved - 34
                        )

                        text: Hyprland.activeToplevel?.title ?? ""
                        color: Theme.textMuted
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize - 1
                        elide: Text.ElideRight
                        Layout.maximumWidth: Math.min(340, availableWidth)
                        visible: text.length > 0 && availableWidth >= 40
                    }
                }

                // Center section: Clock + Hover Calendar
                Clock {
                    id: clockWidget
                    anchors.centerIn: parent
                    use24Hour: barScope.use24Hour
                    onFormatToggled: barScope.use24Hour = !barScope.use24Hour
                }

                // Right section: SysTray, SystemStats, Bluetooth, Network, Brightness, Audio, Battery, Notifications, Power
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

                    SystemStats {
                        id: statsWidget
                        onMenuOpenChanged: {
                            if (menuOpen)
                                barWindow.closeOtherPopups(statsWidget)
                        }
                    }

                    Bluetooth {
                        id: bluetoothWidget
                        onMenuOpenChanged: {
                            if (menuOpen)
                                barWindow.closeOtherPopups(bluetoothWidget)
                        }
                    }

                    Network {
                        id: networkWidget
                        onMenuOpenChanged: {
                            if (menuOpen)
                                barWindow.closeOtherPopups(networkWidget)
                        }
                    }

                    Brightness {}

                    Audio {}

                    Battery {}

                    NotificationButton {
                        id: notifButton
                        onPanelOpenChanged: {
                            if (panelOpen)
                                barWindow.closeOtherPopups(notifButton)
                        }
                    }

                    PowerMenu {
                        id: powerWidget
                        onMenuOpenChanged: {
                            if (menuOpen)
                                barWindow.closeOtherPopups(powerWidget)
                        }
                    }
                }
            }
        }
    }
}
