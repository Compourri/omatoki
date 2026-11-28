import QtQuick
import Quickshell
import qs.Commons
import qs.Commons as Commons
import "styles"
import "PreviewCard.qml"

// Layout preview harness.
//
// Run with:
//   quickshell -p preview
//
// It opens one window with the dashboard at the three reference panel sizes.
// These are panel dimensions, not monitor resolutions.
ShellRoot {
  FloatingWindow {
    id: window
    title: "Omatoki layout preview"
    color: Commons.Color.background
    implicitWidth: 2450
    implicitHeight: 980
    visible: true

    Row {
      anchors.centerIn: parent
      spacing: Style.space(24)

      Column {
        spacing: Style.space(6)
        Text {
          text: "585 × 862"
          color: Theme.dim(Commons.Color.foreground, 0.6)
          font.family: Style.font.family
          font.pixelSize: Style.font.caption
          font.letterSpacing: 1
        }
        PreviewCard { panelWidth: 585; panelHeight: 862 }
      }

      Column {
        spacing: Style.space(6)
        Text {
          text: "766 × 840"
          color: Theme.dim(Commons.Color.foreground, 0.6)
          font.family: Style.font.family
          font.pixelSize: Style.font.caption
          font.letterSpacing: 1
        }
        PreviewCard { panelWidth: 766; panelHeight: 840 }
      }

      Column {
        spacing: Style.space(6)
        Text {
          text: "1000 × 900"
          color: Theme.dim(Commons.Color.foreground, 0.6)
          font.family: Style.font.family
          font.pixelSize: Style.font.caption
          font.letterSpacing: 1
        }
        PreviewCard { panelWidth: 1000; panelHeight: 900 }
      }
    }
  }
}
