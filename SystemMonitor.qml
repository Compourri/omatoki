import QtQuick
import Model.js as Model
import qs.Commons
import qs.Ui

// Omatoki SystemMonitor – CPU, RAM and disk monitoring footer
// Three equal columns with icon, label, and progress bar.
// Polls only while panel is open. Content-driven height.

Row {
    id: root
    Layout.fillWidth: true
    Layout.minimumHeight: Style.space(60)
    Layout.preferredHeight: Style.space(60)
    Layout.maximumHeight: Style.space(80)
    Layout.leftMargin: Style.space(10)
    Layout.rightMargin: Style.space(10)
    spacing: Style.space(20) // consistent gutter between the three monitors

    // Each meter gets an equal share of the row width, with a
    // minimum that ensures the icon + label + bar are legible.
    Layout.minimumWidth: Math.max(120, parent.width / 3)
    Layout.preferredWidth: parent.width
    Layout.maximumWidth: parent.width

    Repeater {
        model: 3
        delegate: Item {
            id: meterCell
            Layout.minimumWidth: Math.max(120, parent.width / 3)
            Layout.preferredWidth: Math.max(120, parent.width / 3)
            Layout.maximumWidth: Math.max(160, parent.width / 3 + 40)
            Layout.minimumHeight: Style.space(56)
            Layout.preferredHeight: Style.space(56)
            Layout.maximumHeight: Style.space(60)

            // Each meter gets an equal share of the row width, with a
            // minimum that ensures the icon + label + bar are legible.
            readonly property string labelText: index === 0 ? "CPU" : index === 1 ? "RAM" : "DISK"
            readonly property string iconText: index === 0 ? "󰻠" : index === 1 ? "󰘚" : "󰋊"
            readonly property int usage: index === 0 ? sysMonItem.cpuUsage : index === 1 ? sysMonItem.ramUsage : sysMonItem.diskUsage

            // Optional separator rule between meters.
            Rectangle {
                visible: meterCell.index > 0
                Layout.x: 0
                Layout.y: 0
                Layout.width: Style.spacing.hairline
                Layout.height: parent.height
                color: root.contentForeground
                opacity: 0.12
            }

            Row {
                id: meterContent
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumWidth: parent.width - Style.space(20)
                Layout.preferredWidth: parent.width - Style.space(20)
                Layout.maximumWidth: parent.width - Style.space(20)
                Layout.minimumHeight: Math.max(meterIcon.implicitHeight, meterCol.implicitHeight)
                Layout.preferredHeight: Math.max(meterIcon.implicitHeight, meterCol.implicitHeight)
                Layout.maximumHeight: Math.max(meterIcon.implicitHeight, meterCol.implicitHeight) + Style.space(6)
                Layout.leftMargin: Style.space(10)
                Layout.rightMargin: Style.space(10)
                Layout.verticalAlignment: Text.AlignVCenter
                Layout.spacing: Style.space(12)

                Text {
                    id: meterIcon
                    Layout.verticalCenter: parent.verticalCenter
                    text: meterCell.iconText
                    color: Qt.darker(root.contentForeground, 1.4)
                    font.family: root.contentFontFamily
                    font.pixelSize: Style.space(24)
                }

                Column {
                    id: meterCol
                    // Column width fills the remaining space after the icon.
                    // The icon has fixed width; the column takes the rest.
                    Layout.fillWidth: true
                    Layout.minimumWidth: parent.width - meterIcon.width - meterCell.leftMargin - meterCell.rightMargin
                    Layout.preferredWidth: parent.width - meterIcon.width - meterCell.leftMargin - meterCell.rightMargin
                    Layout.maximumWidth: parent.width - meterIcon.width - meterCell.leftMargin - meterCell.rightMargin
                    Layout.spacing: Style.space(5)

                    Row {
                        Layout.fillWidth: true
                        Layout.minimumHeight: Style.space(28)
                        Layout.preferredHeight: Style.space(28)
                        Layout.maximumHeight: Style.space(28) + Style.space(4)
                        Layout.spacing: Style.space(28)

                        Text { text: meterCell.labelText; color: Qt.darker(root.contentForeground, 1.5); font.family: root.contentFontFamily; font.pixelSize: Style.font.bodySmall; font.letterSpacing: 1 }
                        Text { text: meterCell.usage + "%"; color: root.contentForeground; font.family: root.contentFontFamily; font.pixelSize: Style.font.bodySmall; font.bold: true }
                    }

                    // Progress bar — width is the column width, progress fills it.
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.minimumHeight: Style.space(6)
                        Layout.preferredHeight: Style.space(6)
                        Layout.maximumHeight: Style.space(6)
                        Layout.minimumWidth: parent.width
                        Layout.preferredWidth: parent.width
                        Layout.maximumWidth: parent.width
                        radius: Style.cornerRadius > 0 ? Style.space(3) : 0
                        color: Qt.rgba(root.contentForeground.r, root.contentForeground.g, root.contentForeground.b, 0.12)
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.minimumWidth: parent.width * (meterCell.usage / 100)
                            Layout.preferredWidth: parent.width * (meterCell.usage / 100)
                            Layout.maximumWidth: parent.width * (meterCell.usage / 100)
                            Layout.minimumHeight: parent.height
                            Layout.preferredHeight: parent.height
                            Layout.maximumHeight: parent.height
                            radius: Style.cornerRadius > 0 ? Style.space(3) : 0
                            color: Style.selectedStateColor(root.contentForeground, Commons.Color.accent)
                            Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                        }
                    }
                }
            }
        }
    }
}