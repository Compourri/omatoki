import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons
import "../styles"

// Current conditions on the left, the four future days on the right. The
// split is horizontal at every supported panel width; there is no stacking
// breakpoint, so the forecast columns simply share whatever width is left.
RowLayout {
  id: root

  property string location: ""
  property string condition: ""
  property string temperature: ""
  property string unit: "°C"
  property string feelsLike: ""
  property string wind: ""
  property string humidity: ""
  property string icon: ""
  property var forecast: []
  property string status: ""
  property color foreground: Commons.Color.foreground
  property string fontFamily: Style.font.family

  signal editLocationRequested()

  spacing: Theme.sectionGap

  ColumnLayout {
    Layout.preferredWidth: Style.space(210)
    Layout.maximumWidth: Style.space(240)
    spacing: Style.space(2)

    RowLayout {
      Layout.fillWidth: true
      spacing: Style.space(6)

      Text {
        text: "\uf041"
        color: Theme.dim(root.foreground, 0.6)
        font.family: root.fontFamily
        font.pixelSize: Style.font.bodySmall
      }

      Text {
        Layout.fillWidth: true
        elide: Text.ElideRight
        text: root.location !== "" ? root.location.toUpperCase() : "SET LOCATION"
        color: Theme.dim(root.foreground, 0.7)
        font.family: root.fontFamily
        font.pixelSize: Style.font.bodySmall
        font.letterSpacing: 1
      }

      HoverHandler { cursorShape: Qt.PointingHandCursor }
      TapHandler { onTapped: root.editLocationRequested() }
    }

    RowLayout {
      spacing: Style.space(6)

      Text {
        text: root.icon
        color: root.foreground
        font.family: root.fontFamily
        font.pixelSize: Style.font.displayLarge
      }

      Text {
        text: root.temperature !== "" ? root.temperature : "—"
        color: root.foreground
        font.family: root.fontFamily
        font.pixelSize: Math.round(Style.font.displayLarge * 1.55)
        font.bold: true
        font.letterSpacing: -1
      }

      Text {
        Layout.alignment: Qt.AlignTop
        Layout.topMargin: Style.space(8)
        text: root.unit
        color: Theme.dim(root.foreground, 0.75)
        font.family: root.fontFamily
        font.pixelSize: Style.font.title
      }
    }

    Text {
      Layout.fillWidth: true
      visible: text !== ""
      text: root.condition
      color: Theme.dim(root.foreground, 0.75)
      font.family: root.fontFamily
      font.pixelSize: Style.font.bodySmall
      elide: Text.ElideRight
    }

    Text {
      Layout.fillWidth: true
      text: {
        var parts = []
        if (root.feelsLike !== "") parts.push("Feels " + root.feelsLike)
        if (root.wind !== "") parts.push(root.wind)
        if (root.humidity !== "") parts.push(root.humidity)
        return parts.join("  ·  ")
      }
      visible: text !== ""
      color: Theme.dim(root.foreground, 0.5)
      font.family: root.fontFamily
      font.pixelSize: Style.font.caption
      elide: Text.ElideRight
    }

    Text {
      Layout.fillWidth: true
      visible: text !== ""
      text: root.status
      color: Theme.dim(root.foreground, 0.5)
      font.family: root.fontFamily
      font.pixelSize: Style.font.caption
      elide: Text.ElideRight
    }
  }

  Rectangle {
    Layout.fillHeight: true
    Layout.preferredWidth: Style.spacing.hairline
    Layout.topMargin: Style.space(4)
    Layout.bottomMargin: Style.space(4)
    color: Theme.alpha(root.foreground, 0.14)
  }

  RowLayout {
    Layout.fillWidth: true
    spacing: Style.space(8)

    Repeater {
      model: root.forecast

      ColumnLayout {
        required property var modelData
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignTop
        spacing: Style.space(2)

        Text {
          Layout.fillWidth: true
          horizontalAlignment: Text.AlignHCenter
          text: modelData.label
          color: Theme.dim(root.foreground, 0.6)
          font.family: root.fontFamily
          font.pixelSize: Style.font.caption
          font.letterSpacing: 1
          elide: Text.ElideRight
        }

        Text {
          Layout.fillWidth: true
          horizontalAlignment: Text.AlignHCenter
          text: modelData.icon
          color: root.foreground
          font.family: root.fontFamily
          font.pixelSize: Style.font.iconLarge
        }

        RowLayout {
          Layout.fillWidth: true
          spacing: Style.space(3)
          Layout.alignment: Qt.AlignHCenter

          Text {
            text: modelData.max
            color: root.foreground
            font.family: root.fontFamily
            font.pixelSize: Style.font.bodySmall
            font.bold: true
          }

          Text {
            text: modelData.min
            color: Theme.dim(root.foreground, 0.5)
            font.family: root.fontFamily
            font.pixelSize: Style.font.bodySmall
          }
        }
      }
    }
  }
}
