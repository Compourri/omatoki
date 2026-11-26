import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui
import "Model.js" as Model

// Omatoki Header – Clock and date side-by-side
// Keeps every omarchy.clock behaviour for format cycling, vertical mode,
// timezone picker, and IPC integration.

Row {
    id: root
    spacing: Style.space(12)
    Layout.fillWidth: true

    // Text block: left-aligned, responsive size
    Item {
        id: timeBlock
        width: Math.min(parent.width - Style.space(160),
                        Math.max(timeRow.implicitWidth + Style.space(24),
                                 Math.round(parent.width * 0.55)))
        height: root.rowHeight

        Row {
            id: timeRow
            anchors.verticalCenter: parent.verticalCenter
            width: timeMain.implicitWidth + (ampm.visible ? Style.space(10) + ampm.implicitWidth : 0)
            height: timeMain.implicitHeight

            Text {
                id: timeMain
                anchors.left: parent.left
                anchors.bottom: parent.bottom
                text: root.heroTimeParts[0]
                color: root.contentForeground
                font.family: root.contentFontFamily
                font.pixelSize: clockSection.timeSize
                font.bold: true
                font.letterSpacing: -1
            }
            Text {
                id: ampm
                visible: root.heroTimeParts[1] !== ""
                anchors.left: timeMain.right
                anchors.leftMargin: Style.space(10)
                anchors.bottom: parent.bottom
                text: root.heroTimeParts[1]
                color: root.contentForeground
                font.family: root.contentFontFamily
                font.pixelSize: Math.round(clockSection.timeSize * 0.34)
                font.bold: true
                font.letterSpacing: 1
            }
        }
    }

    // Vertical divider rule between time and date areas
    Rectangle {
        id: headerDivider
        x: timeBlock.width + Style.space(20)
        y: Math.round((clockSection.rowHeight - headerDivider.implicitHeight) / 2)
        width: Style.spacing.hairline
        height: Math.round(clockSection.rowHeight * 0.8)
        color: root.contentForeground
        opacity: 0.2
    }

    // Date block: right side, fills remaining width
    Item {
        id: dateBlock
        x: headerDivider.x + headerDivider.width + Style.space(20)
        width: parent.width - x
        height: clockSection.rowHeight

        Column {
            id: dateCol
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            spacing: Style.space(3)

            Text {
                width: parent.width
                elide: Text.ElideRight
                text: Qt.formatDate(root.today, "dddd")
                color: root.contentForeground
                font.family: root.contentFontFamily
                font.pixelSize: clockSection.dateSize
                font.weight: Font.Light
            }

            Row {
                id: dateRow
                width: parent.width
                height: Math.max(dateIcon.implicitHeight, dateText.implicitHeight)

                Text {
                    id: dateIcon
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: "󰃭"
                    color: root.contentForeground
                    font.family: root.contentFontFamily
                    font.pixelSize: Math.round(clockSection.dateSize * 0.85)
                }
                Text {
                    id: dateText
                    anchors.left: dateIcon.right
                    anchors.leftMargin: Style.space(8)
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    text: {
                        var fmt = root.heroDateFormat
                        if (fmt.indexOf("ww") !== -1) fmt = fmt.replace(/ww/g, Model.isoWeekLiteral(root.today.getFullYear(), root.today.getMonth(), root.today.getDate()))
                        return Qt.formatDate(root.today, fmt)
                    }
                    color: root.contentForeground
                    font.family: root.contentFontFamily
                    // Reduce size only when the text is genuinely long rather than clipping.
                    font.pixelSize: text.length > 20 ? Math.max(18, Math.round(clockSection.dateSize * 0.7)) : clockSection.dateSize
                    font.bold: true
                    font.letterSpacing: 1
                }
            }
        }
    }
}