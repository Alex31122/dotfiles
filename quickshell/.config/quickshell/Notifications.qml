import Quickshell
import Quickshell.Services.Notifications
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: popupWindow

    anchors {
        top: true
        right: true
    }

    margins {
        top: Theme.barHeight + 10
        right: 12
    }

    exclusiveZone: 0
    color: "transparent"
    visible: NotificationService.popups.length > 0

    implicitWidth: 340
    implicitHeight: Math.max(1, listColumn.implicitHeight)

    ColumnLayout {
        id: listColumn
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
        }
        spacing: 8

        Repeater {
            model: NotificationService.popupsModel

            Rectangle {
                id: card
                required property var modelData

                readonly property bool isCritical: modelData.urgency === NotificationUrgency.Critical
                readonly property bool neverExpires: isCritical || modelData.expireTimeout === 0
                readonly property string iconSource: NotificationService.resolveIcon(modelData)
                readonly property color accentColor: {
                    if (isCritical) return Theme.red
                    if (modelData.urgency === NotificationUrgency.Low) return Theme.textMuted
                    return Theme.accent
                }

                Layout.fillWidth: true
                implicitHeight: cardContent.implicitHeight + 20
                radius: Theme.radius + 2
                color: Theme.background
                border.color: isCritical ? Theme.red : Theme.border
                border.width: 1
                clip: true

                // Barra lateral de urgencia
                Rectangle {
                    anchors {
                        left: parent.left
                        top: parent.top
                        bottom: parent.bottom
                    }
                    width: 4
                    color: card.accentColor
                }

                // HoverHandler mantiene hovered=true incluso sobre botones hijos
                HoverHandler {
                    id: cardHoverHandler
                }

                // Auto-ocultar popup (se pausa al pasar el cursor; criticas o expireTimeout=0 no se ocultan solas)
                Timer {
                    id: expireTimer
                    interval: {
                        const raw = card.modelData.expireTimeout
                        if (raw > 0) {
                            const ms = raw < 100 ? raw * 1000 : raw
                            return Math.max(2500, Math.min(15000, ms))
                        }
                        return 5000
                    }
                    running: !card.neverExpires && !cardHoverHandler.hovered
                    onTriggered: NotificationService.hidePopup(card.modelData)
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: (mouse) => {
                        if (mouse.button === Qt.RightButton)
                            NotificationService.dismiss(card.modelData)
                        else
                            NotificationService.hidePopup(card.modelData)
                    }
                }

                ColumnLayout {
                    id: cardContent
                    anchors {
                        left: parent.left
                        right: parent.right
                        top: parent.top
                        leftMargin: 14
                        rightMargin: 12
                        topMargin: 10
                    }
                    spacing: 4

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        Image {
                            id: notifIcon
                            source: card.iconSource
                            visible: card.iconSource.length > 0 && status === Image.Ready
                            asynchronous: true
                            fillMode: Image.PreserveAspectFit
                            sourceSize.width: 36
                            sourceSize.height: 36
                            Layout.preferredWidth: 36
                            Layout.preferredHeight: 36
                            Layout.alignment: Qt.AlignTop
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4

                            RowLayout {
                                Layout.fillWidth: true

                                Text {
                                    text: card.modelData.appName || "Notification"
                                    color: card.accentColor
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSize - 2
                                    font.bold: true
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }

                                Text {
                                    text: "\uf00d"
                                    color: closeMouse.containsMouse ? Theme.red : Theme.textMuted
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSize - 2

                                    MouseArea {
                                        id: closeMouse
                                        anchors.fill: parent
                                        anchors.margins: -4
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: NotificationService.dismiss(card.modelData)
                                    }
                                }
                            }

                            Text {
                                visible: text.length > 0
                                text: card.modelData.summary ?? ""
                                color: Theme.text
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize
                                font.bold: true
                                wrapMode: Text.Wrap
                                maximumLineCount: 2
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            Text {
                                visible: text.length > 0
                                text: card.modelData.body ?? ""
                                color: Theme.textMuted
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 1
                                wrapMode: Text.Wrap
                                maximumLineCount: 3
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }
                    }

                    // Acciones de la notificacion (si trae botones)
                    RowLayout {
                        visible: card.modelData.actions && card.modelData.actions.length > 0
                        Layout.fillWidth: true
                        Layout.topMargin: 4
                        spacing: 6

                        Repeater {
                            model: card.modelData.actions

                            Rectangle {
                                id: actionBtn
                                required property var modelData

                                Layout.fillWidth: true
                                implicitHeight: 24
                                radius: Theme.radius - 2
                                color: actionMouse.containsMouse ? Theme.surfaceHover : Theme.surface
                                clip: true

                                Text {
                                    anchors.fill: parent
                                    anchors.leftMargin: 6
                                    anchors.rightMargin: 6
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    text: actionBtn.modelData.text
                                    color: Theme.text
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSize - 2
                                    elide: Text.ElideRight
                                }

                                MouseArea {
                                    id: actionMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        const notif = card.modelData
                                        actionBtn.modelData.invoke()
                                        NotificationService.hidePopup(notif)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
