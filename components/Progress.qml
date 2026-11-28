import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons
import "../styles"

// Year progress, plus an independent full-width life row when a birth year
// is configured. The two indicators never share a row, so each keeps the
// full panel width and the same height whether life is enabled or not.
ColumnLayout {
  id: root

  property int year: new Date().getFullYear()
  property int yearPercent: 0
  property bool showLife: false
  property int lifePercent: 0
  property color foreground: Commons.Color.foreground
  property string fontFamily: Style.font.family

  signal lifeEditRequested()

  spacing: Style.space(6)

  component ProgressRow: RowLayout {
    id: row

    property string label: ""
    property int percent: 0
    property bool interactive: false
    property color foreground: Commons.Color.foreground
    property string fontFamily: Style.font.family

    spacing: Style.space(10)

    Text {
      Layout.preferredWidth: Style.space(36)
      text: row.label
      color: Theme.dim(row.foreground, 0.6)
      font.family: row.fontFamily
      font.pixelSize: Style.font.bodySmall
      font.letterSpacing: 1
    }

    Rectangle {
      Layout.fillWidth: true
      Layout.preferredHeight: Style.space(6)
      implicitHeight: Style.space(6)
      Layout.alignment: Qt.AlignVCenter
      radius: Theme.radius > 0 ? height / 2 : 0
      color: Theme.track(row.foreground)

      Rectangle {
        width: parent.width * Math.max(0, Math.min(100, row.percent)) / 100
        height: parent.height
        radius: parent.radius
        color: row.interactive ? Theme.accent : Theme.dim(row.foreground, 0.85)

        Behavior on width {
          NumberAnimation {
            duration: Style.duration(180)
            easing.type: Easing.OutCubic
          }
        }
      }
    }

    Text {
      Layout.preferredWidth: Style.space(38)
      horizontalAlignment: Text.AlignRight
      text: row.percent + "%"
      color: row.interactive ? row.foreground : Theme.dim(row.foreground, 0.85)
      font.family: row.fontFamily
      font.pixelSize: Style.font.bodySmall
    }
  }

  ProgressRow {
    Layout.fillWidth: true
    label: String(root.year)
    percent: root.yearPercent
    foreground: root.foreground
    fontFamily: root.fontFamily
  }

  ProgressRow {
    Layout.fillWidth: true
    visible: root.showLife
    label: "LIFE"
    percent: root.lifePercent
    interactive: true
    foreground: root.foreground
    fontFamily: root.fontFamily

    HoverHandler { cursorShape: Qt.PointingHandCursor }
    TapHandler { onTapped: root.lifeEditRequested() }
  }
}
