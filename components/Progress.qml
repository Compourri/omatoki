import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons
import qs.Ui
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
  property int birthYear: 0
  property int lifeExpectancy: 90
  property bool editingLife: false
  property color foreground: Commons.Color.foreground
  property string fontFamily: Style.font.family

  signal lifeEditRequested()
  signal lifeCommitRequested(string birthText, string expectancyText)
  signal lifeCancelRequested()
  signal lifeClearRequested()

  spacing: Style.space(6)

  onEditingLifeChanged: {
    if (!editingLife) return
    birthField.text = root.birthYear > 0 ? String(root.birthYear) : ""
    expectancyField.text = String(root.lifeExpectancy)
    Qt.callLater(function() {
      birthField.forceActiveFocus()
      birthField.selectAll()
    })
  }

  function commit() {
    root.lifeCommitRequested(birthField.text, expectancyField.text)
  }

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

  // ------------------------------------------------------------ life editor
  RowLayout {
    Layout.fillWidth: true
    visible: root.editingLife
    spacing: Style.space(8)

    TextField {
      id: birthField
      Layout.preferredWidth: Style.space(96)
      Layout.preferredHeight: Style.space(28)
      foreground: root.foreground
      placeholderText: "Birth year"
      font.family: root.fontFamily
      font.pixelSize: Style.font.bodySmall
      verticalPadding: Style.space(3)
      horizontalPadding: Style.space(6)
      validator: IntValidator { bottom: 0; top: 9999 }

      Keys.onPressed: function(event) {
        if (event.key === Qt.Key_Escape) {
          root.lifeCancelRequested()
          event.accepted = true
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
          root.commit()
          event.accepted = true
        } else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
          expectancyField.forceActiveFocus()
          expectancyField.selectAll()
          event.accepted = true
        }
      }
    }

    TextField {
      id: expectancyField
      Layout.preferredWidth: Style.space(120)
      Layout.preferredHeight: Style.space(28)
      foreground: root.foreground
      placeholderText: "Life expectancy"
      font.family: root.fontFamily
      font.pixelSize: Style.font.bodySmall
      verticalPadding: Style.space(3)
      horizontalPadding: Style.space(6)
      validator: IntValidator { bottom: 1; top: 150 }

      Keys.onPressed: function(event) {
        if (event.key === Qt.Key_Escape) {
          root.lifeCancelRequested()
          event.accepted = true
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
          root.commit()
          event.accepted = true
        } else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
          birthField.forceActiveFocus()
          birthField.selectAll()
          event.accepted = true
        }
      }
    }

    PanelActionButton {
      iconText: "\uf00c"
      tooltipText: "Save"
      foreground: root.foreground
      fontFamily: root.fontFamily
      onClicked: root.commit()
    }

    PanelActionButton {
      iconText: "\uf00d"
      tooltipText: "Cancel"
      foreground: root.foreground
      fontFamily: root.fontFamily
      onClicked: root.lifeCancelRequested()
    }

    Item { Layout.fillWidth: true }
  }

  ProgressRow {
    Layout.fillWidth: true
    visible: !root.editingLife
    label: String(root.year)
    percent: root.yearPercent
    foreground: root.foreground
    fontFamily: root.fontFamily

    HoverHandler { cursorShape: Qt.PointingHandCursor }
    TapHandler { onDoubleTapped: root.lifeEditRequested() }
  }

  ProgressRow {
    Layout.fillWidth: true
    visible: !root.editingLife && root.showLife
    label: "LIFE"
    percent: root.lifePercent
    interactive: true
    foreground: root.foreground
    fontFamily: root.fontFamily

    HoverHandler { cursorShape: Qt.PointingHandCursor }
    TapHandler { onDoubleTapped: root.lifeClearRequested() }
  }
}
