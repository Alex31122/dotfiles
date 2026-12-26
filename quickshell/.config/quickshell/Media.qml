import Quickshell
import Quickshell.Services.Mpris
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    property alias menuOpen: mediaPopup.visible
    property double _lastClosedAt: 0

    // Prefer a currently playing player, otherwise fall back to the first active player
    readonly property var player: {
        const list = Mpris.players.values
        if (list.length === 0)
            return null
        for (let i = 0; i < list.length; i++) {
            if (list[i].playbackState === MprisPlaybackState.Playing)
                return list[i]
        }
        return list[0]
    }

    readonly property bool active: player !== null
    readonly property bool playing: active && player.playbackState === MprisPlaybackState.Playing
    readonly property string title: active ? (player.trackTitle || player.identity || "Playing") : ""
    readonly property string artist: active ? (player.trackArtist || "") : ""
    readonly property string album: active ? (player.trackAlbum || "") : ""
    readonly property string artUrl: active ? (player.trackArtUrl || "") : ""

    visible: active

    TextMetrics {
        id: labelMetrics
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize - 1
        text: (root.playing ? "\uf001 " : "\uf04c ") + root.title
    }

    implicitWidth: Math.min(Math.ceil(labelMetrics.advanceWidth) + 18, 180)
    implicitHeight: 24
    radius: Theme.radius
    color: (mediaMouse.containsMouse || menuOpen) ? Theme.surfaceHover : Theme.surface

    Behavior on color {
        ColorAnimation { duration: 150 }
    }

    Text {
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: (root.playing ? "\uf001 " : "\uf04c ") + root.title
        color: root.playing ? Theme.accent : Theme.textMuted
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize - 1
        elide: Text.ElideRight
    }

    MouseArea {
        id: mediaMouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor

        onClicked: (mouse) => {
            if (!root.active)
                return
            if (mouse.button === Qt.RightButton || mouse.button === Qt.MiddleButton) {
                root.player.togglePlaying()
            } else {
                if (!root.menuOpen && Date.now() - root._lastClosedAt < 200)
                    return
                root.menuOpen = !root.menuOpen
            }
        }

        onWheel: (wheel) => {
            if (!root.active)
                return
            if (wheel.angleDelta.y > 0 && root.player.canGoNext)
                root.player.next()
            else if (wheel.angleDelta.y < 0 && root.player.canGoPrevious)
                root.player.previous()
        }
    }

    PopupWindow {
        id: mediaPopup
        visible: false
        grabFocus: true
        color: "transparent"

        onVisibleChanged: {
            if (!visible)
                root._lastClosedAt = Date.now()
        }

        anchor.item: root
        anchor.edges: Edges.Bottom | Edges.Left
        anchor.gravity: Edges.Bottom | Edges.Right
        anchor.margins.top: 6

        implicitWidth: 290
        implicitHeight: popupBody.implicitHeight + 24

        FocusScope {
            anchors.fill: parent
            focus: root.menuOpen
            Keys.onEscapePressed: root.menuOpen = false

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
                    spacing: 10

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        Rectangle {
                            implicitWidth: 52
                            implicitHeight: 52
                            radius: Theme.radius
                            color: Theme.surface
                            clip: true

                            Image {
                                id: artImage
                                anchors.fill: parent
                                source: root.artUrl
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                visible: root.artUrl.length > 0 && status === Image.Ready
                            }

                            Text {
                                anchors.centerIn: parent
                                visible: !artImage.visible
                                text: "\uf001"
                                color: Theme.accent
                                font.family: Theme.fontFamily
                                font.pixelSize: 20
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                text: root.player?.identity || "Media"
                                color: Theme.accent
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 3
                                font.bold: true
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            Text {
                                text: root.title
                                color: Theme.text
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize
                                font.bold: true
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            Text {
                                visible: root.artist.length > 0
                                text: root.artist
                                color: Theme.textMuted
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 2
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            Text {
                                visible: root.album.length > 0
                                text: root.album
                                color: Theme.textMuted
                                opacity: 0.75
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 3
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }
                    }

                    // Playback controls
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 28
                            radius: Theme.radius
                            color: prevMouse.containsMouse ? Theme.surfaceHover : Theme.surface
                            opacity: root.player?.canGoPrevious ? 1.0 : 0.4

                            Text {
                                anchors.centerIn: parent
                                text: "\uf048"
                                color: Theme.text
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 1
                            }

                            MouseArea {
                                id: prevMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: root.player?.canGoPrevious ? Qt.PointingHandCursor : Qt.ArrowCursor
                                onClicked: {
                                    if (root.player?.canGoPrevious)
                                        root.player.previous()
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 28
                            radius: Theme.radius
                            color: playMouse.containsMouse ? Theme.surfaceHover : Theme.accent

                            Text {
                                anchors.centerIn: parent
                                text: root.playing ? "\uf04c" : "\uf04b"
                                color: playMouse.containsMouse ? Theme.accent : Theme.accentText
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 1
                            }

                            MouseArea {
                                id: playMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (root.active)
                                        root.player.togglePlaying()
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 28
                            radius: Theme.radius
                            color: nextMouse.containsMouse ? Theme.surfaceHover : Theme.surface
                            opacity: root.player?.canGoNext ? 1.0 : 0.4

                            Text {
                                anchors.centerIn: parent
                                text: "\uf051"
                                color: Theme.text
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 1
                            }

                            MouseArea {
                                id: nextMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: root.player?.canGoNext ? Qt.PointingHandCursor : Qt.ArrowCursor
                                onClicked: {
                                    if (root.player?.canGoNext)
                                        root.player.next()
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
