import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons
import "../styles"

// Omatoki header: the large time on the left, the date block on the right.
// Purely presentational — the panel hands it formatted strings and the bar's
// foreground colour, so it stays horizontal at every panel width.
RowLayout {
  id: root

  property string timeText: "--:--"
  property string weekdayText: ""
  property string dateText: ""
  property string weekText: ""
  property color foreground: Commons.Color.foreground
  property string fontFamily: Style.font.family

  signal toggleWeekStart()

  spacing: Theme.sectionGap

  readonly property int heroSize: Math.round(Style.font.displayLarge * 2.1)

  Text {
    id: heroTime
    Layout.alignment: Qt.AlignVCenter
    text: root.timeText
    color: root.foreground
    font.family: root.fontFamily
    font.pixelSize: root.heroSize
    font.bold: true
    font.letterSpacing: -1
    // The clock is the one thing that must never elide, so it keeps its
    // natural width and the date block shrinks around it.
    Layout.maximumWidth: Math.max(0, root.width - Style.space(180))
  }

  Item {
    Layout.fillWidth: true
    Layout.minimumWidth: Style.space(8)
  }

  ColumnLayout {
    Layout.alignment: Qt.AlignVCenter
    spacing: Style.space(1)

    Text {
      Layout.alignment: Qt.AlignRight
      text: root.weekdayText
      color: root.foreground
      font.family: root.fontFamily
      font.pixelSize: Style.font.heading
      font.weight: Font.Light
      font.letterSpacing: 0.5
    }

    Text {
      Layout.alignment: Qt.AlignRight
      text: root.dateText
      color: root.foreground
      font.family: root.fontFamily
      font.pixelSize: Style.font.subtitle
      font.bold: true
      font.letterSpacing: 0.5
    }

    Text {
      Layout.alignment: Qt.AlignRight
      visible: text !== ""
      text: root.weekText
      color: Theme.dim(root.foreground)
      font.family: root.fontFamily
      font.pixelSize: Style.font.caption
      font.letterSpacing: 1

      HoverHandler { cursorShape: Qt.PointingHandCursor }
      TapHandler { onTapped: root.toggleWeekStart() }
    }
  }
}
