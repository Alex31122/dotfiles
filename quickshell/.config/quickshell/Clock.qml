import Quickshell
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    property bool use24Hour: false
    property bool calendarOpen: false
    property int openDelay: 500
    signal formatToggled()

    readonly property var enLocale: Qt.locale("en_US")
    property int displayYear: systemClock.date.getFullYear()
    property int displayMonth: systemClock.date.getMonth()

    readonly property int todayYear: systemClock.date.getFullYear()
    readonly property int todayMonth: systemClock.date.getMonth()
    readonly property int todayDay: systemClock.date.getDate()
    readonly property bool isCurrentMonth: displayYear === todayYear && displayMonth === todayMonth

    readonly property var monthNames: [
        "January", "February", "March", "April", "May", "June",
        "July", "August", "September", "October", "November", "December"
    ]
    readonly property var weekDays: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]

    readonly property var calendarDays: {
        const year = root.displayYear
        const month = root.displayMonth
        const firstOfMonth = new Date(year, month, 1)
        const startOffset = (firstOfMonth.getDay() + 6) % 7
        const daysInMonth = new Date(year, month + 1, 0).getDate()
        const daysInPrevMonth = new Date(year, month, 0).getDate()

        const cells = []
        for (let i = startOffset - 1; i >= 0; i--) {
            cells.push({
                day: daysInPrevMonth - i,
                inMonth: false,
                isToday: false
            })
        }
        for (let d = 1; d <= daysInMonth; d++) {
            cells.push({
                day: d,
                inMonth: true,
                isToday: year === root.todayYear && month === root.todayMonth && d === root.todayDay
            })
        }
        let nextDay = 1
        while (cells.length < 42) {
            cells.push({
                day: nextDay++,
                inMonth: false,
                isToday: false
            })
        }
        return cells
    }

    function resetToToday() {
        root.displayYear = root.todayYear
        root.displayMonth = root.todayMonth
    }

    function changeMonth(delta) {
        const d = new Date(root.displayYear, root.displayMonth + delta, 1)
        root.displayYear = d.getFullYear()
        root.displayMonth = d.getMonth()
    }

    function updateHoverState() {
        if (clockHover.hovered || calendarHover.hovered) {
            closeTimer.stop()
            if (!root.calendarOpen && clockHover.hovered)
                openTimer.restart()
        } else {
            openTimer.stop()
            if (root.calendarOpen)
                closeTimer.restart()
        }
    }

    implicitWidth: clockText.implicitWidth + 16
    implicitHeight: 24
    radius: Theme.radius
    color: (clockHover.hovered || calendarOpen) ? Theme.surfaceHover : Theme.surface

    Behavior on color {
        ColorAnimation { duration: 150 }
    }

    SystemClock {
        id: systemClock
        precision: SystemClock.Minutes
    }

    Timer {
        id: openTimer
        interval: root.openDelay
        onTriggered: {
            if (clockHover.hovered && !root.calendarOpen) {
                root.resetToToday()
                root.calendarOpen = true
            }
        }
    }

    Timer {
        id: closeTimer
        interval: 220
        onTriggered: {
            if (!clockHover.hovered && !calendarHover.hovered)
                root.calendarOpen = false
        }
    }

    Text {
        id: clockText
        anchors.centerIn: parent
        text: "\uf017  " + systemClock.date.toLocaleString(
            root.enLocale,
            root.use24Hour ? "ddd d MMM  HH:mm" : "ddd d MMM  hh:mm AP"
        )
        color: Theme.text
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        font.bold: true
    }

    HoverHandler {
        id: clockHover
        onHoveredChanged: root.updateHoverState()
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.formatToggled()
    }

    PopupWindow {
        id: calendarPopup
        visible: root.calendarOpen
        color: "transparent"

        anchor.item: root
        anchor.edges: Edges.Bottom
        anchor.gravity: Edges.Bottom
        anchor.margins.top: 6

        implicitWidth: 260
        implicitHeight: calendarContent.implicitHeight + 24

        Rectangle {
            anchors.fill: parent
            radius: Theme.radius + 2
            color: Theme.background
            border.color: Theme.border
            border.width: 1

            HoverHandler {
                id: calendarHover
                onHoveredChanged: root.updateHoverState()
            }

            ColumnLayout {
                id: calendarContent
                anchors {
                    left: parent.left
                    right: parent.right
                    top: parent.top
                    margins: 12
                }
                spacing: 8

                // Encabezado del mes con navegacion < Mes Año >
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    Rectangle {
                        implicitWidth: 24
                        implicitHeight: 24
                        radius: Theme.radius - 2
                        color: prevMouse.containsMouse ? Theme.surfaceHover : Theme.surface

                        Text {
                            anchors.centerIn: parent
                            text: "\uf053"
                            color: Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize - 3
                        }

                        MouseArea {
                            id: prevMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.changeMonth(-1)
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                        implicitHeight: 24

                        Text {
                            anchors.centerIn: parent
                            text: root.monthNames[root.displayMonth] + " " + root.displayYear
                            color: titleMouse.containsMouse && !root.isCurrentMonth ? Theme.accent : Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize
                            font.bold: true
                        }

                        MouseArea {
                            id: titleMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: root.isCurrentMonth ? Qt.ArrowCursor : Qt.PointingHandCursor
                            onClicked: {
                                if (!root.isCurrentMonth)
                                    root.resetToToday()
                            }
                        }
                    }

                    Rectangle {
                        implicitWidth: 24
                        implicitHeight: 24
                        radius: Theme.radius - 2
                        color: nextMouse.containsMouse ? Theme.surfaceHover : Theme.surface

                        Text {
                            anchors.centerIn: parent
                            text: "\uf054"
                            color: Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize - 3
                        }

                        MouseArea {
                            id: nextMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.changeMonth(1)
                        }
                    }
                }

                // Dias de la semana (Lunes a Domingo)
                Grid {
                    Layout.fillWidth: true
                    columns: 7
                    rowSpacing: 2
                    columnSpacing: 2

                    Repeater {
                        model: root.weekDays

                        Item {
                            required property string modelData
                            width: Math.floor((calendarContent.width - 12) / 7)
                            height: 22

                            Text {
                                anchors.centerIn: parent
                                text: parent.modelData
                                color: Theme.textMuted
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 2
                                font.bold: true
                            }
                        }
                    }
                }

                // Cuadricula de dias del mes
                Grid {
                    Layout.fillWidth: true
                    columns: 7
                    rowSpacing: 2
                    columnSpacing: 2

                    Repeater {
                        model: root.calendarDays

                        Rectangle {
                            id: dayCell
                            required property var modelData

                            width: Math.floor((calendarContent.width - 12) / 7)
                            height: 28
                            radius: Theme.radius - 2
                            color: modelData.isToday ? Theme.accent : "transparent"

                            Text {
                                anchors.centerIn: parent
                                text: dayCell.modelData.day
                                color: dayCell.modelData.isToday
                                    ? Theme.accentText
                                    : (dayCell.modelData.inMonth ? Theme.text : Theme.textMuted)
                                opacity: dayCell.modelData.inMonth || dayCell.modelData.isToday ? 1.0 : 0.4
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize - 1
                                font.bold: dayCell.modelData.isToday
                            }
                        }
                    }
                }

                // Pie: indicador de formato + boton Hoy si se navego a otro mes
                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: 2

                    Text {
                        text: root.use24Hour ? "24h format · Click for 12h" : "12h format · Click for 24h"
                        color: Theme.textMuted
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize - 3
                        Layout.fillWidth: true
                    }

                    Rectangle {
                        visible: !root.isCurrentMonth
                        implicitWidth: todayLabel.implicitWidth + 10
                        implicitHeight: 20
                        radius: Theme.radius - 2
                        color: todayMouse.containsMouse ? Theme.surfaceHover : Theme.surface

                        Text {
                            id: todayLabel
                            anchors.centerIn: parent
                            text: "Today"
                            color: Theme.accent
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize - 3
                            font.bold: true
                        }

                        MouseArea {
                            id: todayMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.resetToToday()
                        }
                    }
                }
            }
        }
    }
}
