import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../styles"

// Monthly calendar: navigation, weekday headings painted with the ISO week
// numbers, and a fixed six-week grid so the panel height never jumps between
// months. Purely presentational; the panel owns the month state and signals.
ColumnLayout {
  id: root

  property string monthTitle: ""
  property var weekdayLabels: []
  property var weeks: []
  property color foreground: Commons.Color.foreground
  property string fontFamily: Style.font.family

  signal previousMonth()
  signal nextMonth()
  signal toggleWeekStart()

  spacing: Style.space(4)

  readonly property int weekColumnWidth: Math.max(Style.space(18), Math.round(Style.font.caption * 2))
  readonly property int cellSpacing: Style.space(4)

  RowLayout {
    Layout.fillWidth: true
    spacing: root.cellSpacing

    PanelActionButton {
      iconText: "\uf060"
      tooltipText: "Previous month"
      foreground: root.foreground
      fontFamily: root.fontFamily
      onClicked: root.previousMonth()
    }

    Item { Layout.fillWidth: true }

    Text {
      Layout.alignment: Qt.AlignVCenter
      text: root.monthTitle
      color: root.foreground
      font.family: root.fontFamily
      font.pixelSize: Style.font.heading
      font.bold: true
    }

    Item { Layout.fillWidth: true }

    PanelActionButton {
      iconText: "\uf061"
      tooltipText: "Next month"
      foreground: root.foreground
      fontFamily: root.fontFamily
      onClicked: root.nextMonth()
    }
  }

  // Weekday headings. The week-number column is fixed so the headings line
  // up exactly with the rows below.
  RowLayout {
    Layout.fillWidth: true
    spacing: root.cellSpacing

    Item {
      Layout.preferredWidth: root.weekColumnWidth
      Layout.preferredHeight: Style.font.caption + Style.space(6)

      Text {
        anchors.centerIn: parent
        text: "W"
        color: Theme.dim(root.foreground, 0.55)
        font.family: root.fontFamily
        font.pixelSize: Style.font.caption
        font.bold: true
        font.letterSpacing: 1
      }

      HoverHandler { cursorShape: Qt.PointingHandCursor }
      TapHandler { onTapped: root.toggleWeekStart() }
    }

    Repeater {
      model: root.weekdayLabels

      Text {
        required property string modelData
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignHCenter
        text: modelData
        color: Theme.dim(root.foreground, 0.55)
        font.family: root.fontFamily
        font.pixelSize: Style.font.bodySmall
        font.letterSpacing: 1
        font.bold: true
        elide: Text.ElideRight
      }
    }
  }

  Repeater {
    model: root.weeks

    RowLayout {
      required property var modelData
      Layout.fillWidth: true
      spacing: root.cellSpacing

      Text {
        Layout.preferredWidth: root.weekColumnWidth
        Layout.preferredHeight: Theme.dayCellHeight
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: modelData.week
        color: Theme.dim(root.foreground, 0.35)
        font.family: root.fontFamily
        font.pixelSize: Style.font.caption
      }

      Repeater {
        model: modelData.days

        Rectangle {
          required property var modelData
          Layout.fillWidth: true
          Layout.preferredHeight: Theme.dayCellHeight
          Layout.minimumHeight: Theme.dayCellHeight
          implicitHeight: Theme.dayCellHeight
          radius: Theme.radius

          color: modelData.today ? Theme.alpha(root.foreground, 0.14) : "transparent"
          border.width: modelData.today ? Style.spacing.hairline : 0
          border.color: Theme.accent

          Text {
            anchors.centerIn: parent
            text: modelData.day
            color: !modelData.inMonth
              ? Theme.dim(root.foreground, 0.28)
              : (modelData.today ? root.foreground : Theme.dim(root.foreground, modelData.weekend ? 0.65 : 1))
            font.family: root.fontFamily
            font.pixelSize: Style.font.title
            font.bold: modelData.today
          }
        }
      }
    }
  }
}
