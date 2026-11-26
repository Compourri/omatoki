import QtQuick
import Quickshell
import Model.js as Model
import qs.Commons
import qs.Ui

// Omatoki Calendar – Monthly calendar grid with navigation
// Fixed structure: month navigation → weekday headings → six calendar rows with week numbers

Column {
    id: root
    spacing: Style.space(6)
    Layout.fillWidth: true
    Layout.fillHeight: true

    // ---- Month navigation row ----
    Row {
        id: navRow
        Layout.minimumWidth: parent.width
        Layout.maximumWidth: parent.width
        Layout.fillWidth: true
        Layout.minimumHeight: Math.max(prevMonthBtn.implicitHeight + Style.space(4),
                                         Text.implicitHeight + Style.space(8))

        PanelActionButton {
            id: prevMonthBtn
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            iconText: "󰅁"
            tooltipText: "Previous month"
            foreground: root.contentForeground
            fontFamily: root.contentFontFamily
            fontSize: Style.space(26)
            onClicked: root.moveMonth(-1)
        }
        Text {
            anchors.centerIn: parent
            text: Qt.formatDate(root.viewDate, "MMMM yyyy")
            color: root.contentForeground
            font.family: root.contentFontFamily
            font.pixelSize: Style.font.heading
        }
        PanelActionButton {
            id: nextMonthBtn
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            iconText: "󰅂"
            tooltipText: "Next month"
            foreground: root.contentForeground
            fontFamily: root.contentFontFamily
            fontSize: Style.space(26)
            onClicked: root.moveMonth(1)
        }
    }

    // ---- Weekday headings row ----
    Row {
        id: headerRow
        Layout.fillWidth: true
        spacing: root.cellSpacing

        // Week number column header
        Rectangle {
            id: weekHeader
            Layout.minimumWidth: root.weekColumnWidth
            Layout.preferredWidth: root.weekColumnWidth
            Layout.maximumWidth: root.weekColumnWidth
            height: root.headerHeight
            radius: Style.cornerRadius
            color: weekStartMouse.containsMouse ? Style.hoverFillFor(root.contentForeground, Commons.Color.accent) : "transparent"
            Text {
                anchors.centerIn: parent
                text: "W"
                color: weekStartMouse.containsMouse ? Style.hoverStateColor(root.contentForeground, Commons.Color.accent) : Qt.darker(root.contentForeground, 1.9)
                font.family: root.contentFontFamily
                font.pixelSize: Style.font.caption
                font.letterSpacing: 1
                font.bold: true
            }
            MouseArea {
                id: weekStartMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.toggleWeekStart()
            }
            PanelToolTip { visible: weekStartMouse.containsMouse; text: "Start weeks on " + root.nextWeekStartLabel; fontFamily: root.contentFontFamily }
        }
        // Gutter between week number and day columns
        Item { Layout.minimumWidth: root.gutterWidth; Layout.maximumWidth: root.gutterWidth; height: root.headerHeight }
        // Seven day headings — even distribution
        Repeater {
            model: root.weekdays
            delegate: Text {
                Layout.fillWidth: true
                Layout.minimumWidth: 24
                Layout.maximumWidth: 100
                Layout.maximumHeight: root.headerHeight
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: root.weekdayLabel(modelData)
                color: Qt.darker(root.contentForeground, 1.5)
                font.family: root.contentFontFamily
                font.pixelSize: Style.font.bodySmall
                font.letterSpacing: 1
                font.bold: true
                elide: Text.ElideRight
            }
        }
    }

    // ---- Six calendar rows ----
    Repeater {
        model: root.weeks
        delegate: Row {
            Layout.fillWidth: true
            spacing: root.cellSpacing

            // Week number column — fixed narrow width, vertically centered
            Text {
                Layout.minimumWidth: root.weekColumnWidth
                Layout.maximumWidth: root.weekColumnWidth
                Layout.alignment: Text.AlignHCenter | Text.AlignVCenter
                text: modelData.week
                color: Qt.darker(root.contentForeground, 1.9)
                font.family: root.contentFontFamily
                font.pixelSize: Style.font.caption
            }
            // Gutter between week number and day columns
            Item { Layout.minimumWidth: root.gutterWidth; Layout.maximumWidth: root.gutterWidth; height: root.cellHeight }
            // Seven day cells — even distribution
            Repeater {
                model: modelData.days
                delegate: Item {
                    Layout.fillWidth: true
                    Layout.minimumHeight: root.cellHeight
                    Layout.maximumHeight: root.cellHeight
                    // Each day column gets an even share of the available width
                    // Use a preferred width computed from the available space divided
                    // by 7 day columns, with a minimum of 36px for legibility.
                    Rectangle {
                        id: dayCell
                        Layout.fillWidth: true
                        Layout.preferredWidth: Math.max(36, Math.floor((parent.width - root.weekColumnWidth - root.gutterWidth) / 7))
                        Layout.maximumWidth: Math.max(56, Math.floor((parent.width - root.weekColumnWidth - root.gutterWidth) / 7) + 20)
                        height: root.cellHeight
                        radius: Style.cornerRadius
                        color: "transparent"
                        border.width: modelData.today ? Style.spacing.hairline : 0
                        border.color: Style.selectedBorderFor(root.contentForeground, Commons.Color.accent)
                        Text {
                            anchors.centerIn: parent
                            text: modelData.day
                            color: modelData.inMonth ? (modelData.weekend ? Qt.darker(root.contentForeground, 1.45) : root.contentForeground) : Qt.darker(root.contentForeground, 2.2)
                            font.family: root.contentFontFamily
                            font.pixelSize: Style.font.title
                            font.bold: modelData.today
                        }
                    }
                }
            }
        }
    }
}