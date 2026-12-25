import Quickshell
import Quickshell.Services.Notifications
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    property alias panelOpen: historyPopup.visible
    property double _lastClosedAt: 0

    readonly property int count: NotificationService.tracked.values.length
    readonly property string icon: NotificationService.dnd ? "\uf1f6" : "\uf0f3"

    implicitWidth: bellText.implicitWidth + 16
    implicitHeight: 24
    radius: Theme.radius
    color: (bellMouse.containsMouse || panelOpen) ? Theme.surfaceHover : Theme.surface

    Behavior on color {
        ColorAnimation { duration: 150 }
    }

    Text {
        id: bellText
        anchors.centerIn: parent
        text: root.count > 0 ? (root.icon + " " + root.count) : root.icon
        color: NotificationService.dnd ? Theme.textMuted : (root.count > 0 ? Theme.accent : Theme.text)
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize - 1
    }

    MouseArea {
        id: bellMouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor

        onClicked: (mouse) => {
            if (mouse.button === Qt.RightButton) {
                NotificationService.dnd = !NotificationService.dnd
            } else {
                if (!root.panelOpen && Date.now() - root._lastClosedAt < 200)
                    return
                root.panelOpen = !root.panelOpen
            }
        }
    }

    PopupWindow {
        id: historyPopup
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

        implicitWidth: 320
        implicitHeight: Math.min(panelContent.implicitHeight + 24, 420)

        FocusScope {
            anchors.fill: parent
            focus: root.panelOpen
            Keys.onEscapePressed: root.panelOpen = false

            Rectangle {
                anchors.fill: parent
                radius: Theme.radius + 2
                color: Theme.background
                border.color: Theme.border
                border.width: 1

                ColumnLayout {
                    id: panelContent
                    anchors {
                        left: parent.left
                        right: parent.right
                        top: parent.top
                        margins: 12
                    }
                    spacing: 10

                    // Encabezado: titulo, DND y Limpiar
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Text {
                            text: "\uf0f3  Notifications"
                            color: Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize
                            font.bold: true
                            Layout.fillWidth: true
                        }

                        Rectangle {
                            implicitWidth: dndLabel.implicitWidth + 12
                            implicitHeight: 22
                            radius: Theme.radius
                            color: NotificationService.dnd ? Theme.yellow : Theme.surface

                            Text {
                                id: dndLabel
                                anchors.centerIn: parent
                                text: NotificationService.dnd ? "DND ON" : "DND"
                                color: NotificationService.dnd ? Theme.accentText : Theme.textMuted
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 2
                                font.bold: true
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: NotificationService.dnd = !NotificationService.dnd
                            }
                        }

                        Rectangle {
                            visible: root.count > 0
                            implicitWidth: clearLabel.implicitWidth + 12
                            implicitHeight: 22
                            radius: Theme.radius
                            color: clearMouse.containsMouse ? Theme.red : Theme.surface

                            Text {
                                id: clearLabel
                                anchors.centerIn: parent
                                text: "Clear"
                                color: clearMouse.containsMouse ? Theme.accentText : Theme.text
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 2
                            }

                            MouseArea {
                                id: clearMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: NotificationService.clearAll()
                            }
                        }
                    }

                    // Lista de notificaciones recientes (mas recientes primero)
                    Flickable {
                        Layout.fillWidth: true
                        implicitHeight: root.count > 0 ? Math.min(historyList.implicitHeight, 320) : 48
                        contentHeight: historyList.implicitHeight
                        clip: true

                        ColumnLayout {
                            id: historyList
                            width: parent.width
                            spacing: 6

                            Repeater {
                                model: NotificationService.historyModel

                                Rectangle {
                                    id: histItem
                                    required property var modelData

                                    readonly property bool isCritical: modelData.urgency === NotificationUrgency.Critical
                                    readonly property string iconSource: NotificationService.resolveIcon(modelData)
                                    readonly property color accentColor: {
                                        if (isCritical) return Theme.red
                                        if (modelData.urgency === NotificationUrgency.Low) return Theme.textMuted
                                        return Theme.accent
                                    }

                                    Layout.fillWidth: true
                                    implicitHeight: histContent.implicitHeight + 16
                                    radius: Theme.radius
                                    color: Theme.surface
                                    clip: true

                                    Rectangle {
                                        anchors {
                                            left: parent.left
                                            top: parent.top
                                            bottom: parent.bottom
                                        }
                                        width: 3
                                        color: histItem.accentColor
                                    }

                                    ColumnLayout {
                                        id: histContent
                                        anchors {
                                            left: parent.left
                                            right: parent.right
                                            top: parent.top
                                            leftMargin: 11
                                            rightMargin: 8
                                            topMargin: 8
                                        }
                                        spacing: 4

                                        RowLayout {
                                            Layout.fillWidth: true
                                            spacing: 8

                                            Image {
                                                source: histItem.iconSource
                                                visible: histItem.iconSource.length > 0 && status === Image.Ready
                                                asynchronous: true
                                                fillMode: Image.PreserveAspectFit
                                                sourceSize.width: 28
                                                sourceSize.height: 28
                                                Layout.preferredWidth: 28
                                                Layout.preferredHeight: 28
                                                Layout.alignment: Qt.AlignTop
                                            }

                                            ColumnLayout {
                                                Layout.fillWidth: true
                                                spacing: 2

                                                RowLayout {
                                                    Layout.fillWidth: true

                                                    Text {
                                                        text: histItem.modelData.appName || "Notification"
                                                        color: histItem.accentColor
                                                        font.family: Theme.fontFamily
                                                        font.pixelSize: Theme.fontSize - 2
                                                        font.bold: true
                                                        elide: Text.ElideRight
                                                        Layout.fillWidth: true
                                                    }

                                                    Text {
                                                        text: "\uf00d"
                                                        color: dismissMouse.containsMouse ? Theme.red : Theme.textMuted
                                                        font.family: Theme.fontFamily
                                                        font.pixelSize: Theme.fontSize - 2

                                                        MouseArea {
                                                            id: dismissMouse
                                                            anchors.fill: parent
                                                            anchors.margins: -4
                                                            hoverEnabled: true
                                                            cursorShape: Qt.PointingHandCursor
                                                            onClicked: NotificationService.dismiss(histItem.modelData)
                                                        }
                                                    }
                                                }

                                                Text {
                                                    visible: text.length > 0
                                                    text: histItem.modelData.summary ?? ""
                                                    color: Theme.text
                                                    font.family: Theme.fontFamily
                                                    font.pixelSize: Theme.fontSize - 1
                                                    font.bold: true
                                                    wrapMode: Text.Wrap
                                                    maximumLineCount: 2
                                                    elide: Text.ElideRight
                                                    Layout.fillWidth: true
                                                }

                                                Text {
                                                    visible: text.length > 0
                                                    text: histItem.modelData.body ?? ""
                                                    color: Theme.textMuted
                                                    font.family: Theme.fontFamily
                                                    font.pixelSize: Theme.fontSize - 2
                                                    wrapMode: Text.Wrap
                                                    maximumLineCount: 2
                                                    elide: Text.ElideRight
                                                    Layout.fillWidth: true
                                                }
                                            }
                                        }

                                        RowLayout {
                                            visible: histItem.modelData.actions && histItem.modelData.actions.length > 0
                                            Layout.fillWidth: true
                                            Layout.topMargin: 2
                                            spacing: 6

                                            Repeater {
                                                model: histItem.modelData.actions

                                                Rectangle {
                                                    id: histActionBtn
                                                    required property var modelData

                                                    Layout.fillWidth: true
                                                    implicitHeight: 22
                                                    radius: Theme.radius - 2
                                                    color: histActionMouse.containsMouse ? Theme.surfaceHover : Theme.background
                                                    clip: true

                                                    Text {
                                                        anchors.fill: parent
                                                        anchors.leftMargin: 6
                                                        anchors.rightMargin: 6
                                                        horizontalAlignment: Text.AlignHCenter
                                                        verticalAlignment: Text.AlignVCenter
                                                        text: histActionBtn.modelData.text
                                                        color: Theme.text
                                                        font.family: Theme.fontFamily
                                                        font.pixelSize: Theme.fontSize - 2
                                                        elide: Text.ElideRight
                                                    }

                                                    MouseArea {
                                                        id: histActionMouse
                                                        anchors.fill: parent
                                                        hoverEnabled: true
                                                        cursorShape: Qt.PointingHandCursor
                                                        onClicked: histActionBtn.modelData.invoke()
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            Text {
                                visible: root.count === 0
                                text: "No notifications"
                                color: Theme.textMuted
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 1
                                Layout.alignment: Qt.AlignHCenter
                                Layout.topMargin: 12
                            }
                        }
                    }
                }
            }
        }
    }
}
