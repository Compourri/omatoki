import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../styles"

// Now-playing row: artwork, track metadata, and transport controls.
// Purely presentational; MPRIS wiring arrives in a later stage.
RowLayout {
  id: root

  property bool available: false
  property string title: ""
  property string artist: ""
  property string artUrl: ""
  property bool playing: false
  property bool canPrevious: false
  property bool canNext: false
  property color foreground: Commons.Color.foreground
  property string fontFamily: Style.font.family

  signal previousRequested()
  signal toggleRequested()
  signal nextRequested()

  ArtworkLoader {
    id: artworkLoader
    sourceUrl: root.artUrl
  }

  spacing: Theme.gap

  Rectangle {
    Layout.preferredWidth: Style.space(60)
    Layout.preferredHeight: Style.space(60)
    implicitWidth: Style.space(60)
    implicitHeight: Style.space(60)
    radius: Theme.radius
    color: Theme.surface(root.foreground)
    clip: true

    Image {
      id: artwork
      anchors.fill: parent
      anchors.margins: Style.space(2)
      fillMode: Image.PreserveAspectCrop
      source: artworkLoader.localUrl
      sourceSize.width: 256
      sourceSize.height: 256
      visible: artworkLoader.localUrl !== "" && status !== Image.Error
      asynchronous: true
      cache: false
    }

    Text {
      anchors.centerIn: parent
      visible: artworkLoader.localUrl === "" || artwork.status === Image.Error
      text: "󰝚"
      color: Theme.dim(root.foreground, 0.6)
      font.family: root.fontFamily
      font.pixelSize: Style.font.display
    }
  }

  ColumnLayout {
    Layout.fillWidth: true
    spacing: Style.space(2)

    Text {
      Layout.fillWidth: true
      elide: Text.ElideRight
      textFormat: Text.PlainText
      text: root.title !== "" ? root.title : "No media playing"
      color: root.title !== "" ? root.foreground : Theme.dim(root.foreground, 0.55)
      font.family: root.fontFamily
      font.pixelSize: Style.font.subtitle
      font.bold: true
    }

    Text {
      Layout.fillWidth: true
      elide: Text.ElideRight
      textFormat: Text.PlainText
      text: root.artist
      visible: text !== ""
      color: Theme.dim(root.foreground, 0.6)
      font.family: root.fontFamily
      font.pixelSize: Style.font.bodySmall
    }
  }

  RowLayout {
    spacing: Style.space(6)
    visible: root.available

    PanelActionButton {
      iconText: "\uf048"
      tooltipText: "Previous track"
      foreground: root.foreground
      fontFamily: root.fontFamily
      fontSize: Style.font.iconLarge
      enabled: root.canPrevious
      onClicked: root.previousRequested()
    }

    PanelActionButton {
      iconText: root.playing ? "\uf04c" : "\uf04b"
      tooltipText: root.playing ? "Pause" : "Play"
      foreground: root.foreground
      fontFamily: root.fontFamily
      fontSize: Style.font.icon
      size: Style.space(36)
      bordered: true
      onClicked: root.toggleRequested()
    }

    PanelActionButton {
      iconText: "\uf051"
      tooltipText: "Next track"
      foreground: root.foreground
      fontFamily: root.fontFamily
      fontSize: Style.font.iconLarge
      enabled: root.canNext
      onClicked: root.nextRequested()
    }
  }
}
