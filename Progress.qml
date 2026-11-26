import QtQuick
import Quickshell
import qs.Commons
import qs.Ui

// Omatoki Progress – Year and life progress indicators
// Two separate indicators: year progress bar and optional Memento Mori life bar.

Row {
    id: root
    spacing: Style.space(28)
    Layout.fillWidth: true

    // Year progress indicator
    Item {
        id: yearBlock
        width: root.birthYear > 0 ? Math.round((parent.width - parent.spacing) / 2) : parent.width
        height: Math.max(yearLabel.implicitHeight, Style.space(10))
        TapHandler { enabled: !root.editingLife; onDoubleTapped: root.startEditingLife() }

        Text {
            id: yearLabel
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: parent.today.getFullYear()
            color: Qt.darker(parent.contentForeground, 1.5)
            font.family: parent.contentFontFamily
            font.pixelSize: Style.font.bodySmall
            font.letterSpacing: 1
        }
        Text {
            id: yearPct
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: parent.yearDonePercent + "%"
            color: parent.contentForeground
            font.family: parent.contentFontFamily
            font.pixelSize: Style.font.bodySmall
        }
        Rectangle {
            id: yearBar
            anchors.left: yearLabel.right; anchors.right: yearPct.left
            anchors.leftMargin: Style.space(12); anchors.rightMargin: Style.space(12)
            anchors.verticalCenter: parent.verticalCenter
            height: Style.space(6); radius: Style.cornerRadius > 0 ? height / 2 : 0
            color: Qt.rgba(parent.contentForeground.r, parent.contentForeground.g, parent.contentForeground.b, 0.12)
            Rectangle {
                id: yearBarFill
                anchors.left: parent.left; anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                height: parent.height; radius: parent.radius
                color: Style.selectedStateColor(parent.contentForeground, Commons.Color.accent)
                Behavior on width { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
            }
        }
    }

    // Life progress (Memento Mori) – only when birthYear > 0
    Item {
        id: lifeBlock
        visible: parent.birthYear > 0
        width: Math.round((parent.width - parent.spacing) / 2)
        height: Math.max(lifeLabel.implicitHeight, Style.space(10))
        TapHandler { enabled: visible; onDoubleTapped: root.clearLife() }

        Text {
            id: lifeLabel
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: "LIFE"
            color: Qt.darker(parent.contentForeground, 1.5)
            font.family: parent.contentFontFamily
            font.pixelSize: Style.font.bodySmall
            font.letterSpacing: 1
        }
        Text {
            id: lifePct
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: parent.lifeDonePercent + "%"
            color: parent.contentForeground
            font.family: parent.contentFontFamily
            font.pixelSize: Style.font.bodySmall
        }
        Rectangle {
            id: lifeBar
            anchors.left: lifeLabel.right; anchors.right: lifePct.left
            anchors.leftMargin: Style.space(12); anchors.rightMargin: Style.space(12)
            anchors.verticalCenter: parent.verticalCenter
            height: Style.space(6); radius: Style.cornerRadius > 0 ? height / 2 : 0
            color: Qt.rgba(parent.contentForeground.r, parent.contentForeground.g, parent.contentForeground.b, 0.12)
            Rectangle {
                id: lifeBarFill
                anchors.left: parent.left; anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                height: parent.height; radius: parent.radius
                color: Style.selectedStateColor(parent.contentForeground, Commons.Color.accent)
                Behavior on width { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
            }
        }
        MouseArea {
            anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.NoButton
            PanelToolTip { visible: parent.containsMouse; text: "Memento Mori — double-click to clear"; fontFamily: parent.contentFontFamily }
        }
    }
}