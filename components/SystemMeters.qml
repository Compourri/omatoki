import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons
import "../styles"

// Three equal meters: CPU, memory and root-disk usage. Values arrive from
// the panel's polling service, so this stays pure presentation.
RowLayout {
  id: root

  property int cpu: 0
  property int ram: 0
  property int disk: 0
  property color foreground: Commons.Color.foreground
  property string fontFamily: Style.font.family

  spacing: Theme.sectionGap


  readonly property var meters: [
    { label: "CPU", icon: "󰻠", value: root.cpu },
    { label: "RAM", icon: "󰘚", value: root.ram },
    { label: "DISK", icon: "󰋊", value: root.disk }
  ]

  Repeater {
    model: root.meters

    ColumnLayout {
      required property var modelData
      Layout.fillWidth: true
      spacing: Style.space(5)

      RowLayout {
        Layout.fillWidth: true
        spacing: Style.space(6)

        Text {
          text: modelData.icon
          color: Theme.dim(root.foreground, 0.6)
          font.family: root.fontFamily
          font.pixelSize: Style.font.bodySmall
        }

        Text {
          Layout.fillWidth: true
          text: modelData.label
          color: Theme.dim(root.foreground, 0.6)
          font.family: root.fontFamily
          font.pixelSize: Style.font.caption
          font.letterSpacing: 1
        }

        Text {
          text: modelData.value + "%"
          color: root.foreground
          font.family: root.fontFamily
          font.pixelSize: Style.font.bodySmall
          font.bold: true
        }
      }

      Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: Style.space(5)
        implicitHeight: Style.space(5)
        radius: Theme.radius > 0 ? height / 2 : 0
        color: Theme.track(root.foreground)

        Rectangle {
          width: parent.width * Math.max(0, Math.min(100, modelData.value)) / 100
          height: parent.height
          radius: parent.radius
          color: Theme.dim(root.foreground, 0.85)

          Behavior on width {
            NumberAnimation {
              duration: Style.duration(200)
              easing.type: Easing.OutCubic
            }
          }
        }
      }
    }
  }
}
