import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../styles"

// Weather section: current conditions, four future days, and an inline
// location editor. Purely presentational; the panel owns the service and the
// persisted location.
ColumnLayout {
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

  property bool editing: false
  property bool saving: false
  property var suggestions: []
  property string initialText: ""

  signal editLocationRequested()
  signal locationQueryChanged(string query)
  signal locationCommitRequested(string text, int suggestionIndex)
  signal locationCancelRequested()
  signal locationClearRequested()

  property int activeSuggestion: 0
  onSuggestionsChanged: activeSuggestion = 0
  onEditingChanged: {
    if (editing) {
      activeSuggestion = 0
      locationField.text = initialText
      Qt.callLater(function() {
        locationField.forceActiveFocus()
        locationField.selectAll()
      })
    }
  }

  spacing: Style.space(6)

  // ------------------------------------------------------------- editor row
  RowLayout {
    Layout.fillWidth: true
    visible: root.editing
    spacing: Style.space(6)

    TextField {
      id: locationField
      Layout.fillWidth: true
      Layout.preferredHeight: Style.space(28)
      foreground: root.foreground
      placeholderText: "Search city"
      font.family: root.fontFamily
      font.pixelSize: Style.font.body
      verticalPadding: Style.space(3)

      onTextChanged: if (root.editing) root.locationQueryChanged(text)

      Keys.onPressed: function(event) {
        if (event.key === Qt.Key_Escape) {
          root.locationCancelRequested()
          event.accepted = true
        } else if (event.key === Qt.Key_Down) {
          root.activeSuggestion = Math.min(root.suggestions.length - 1, root.activeSuggestion + 1)
          event.accepted = true
        } else if (event.key === Qt.Key_Up) {
          root.activeSuggestion = Math.max(0, root.activeSuggestion - 1)
          event.accepted = true
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
          root.locationCommitRequested(locationField.text, root.activeSuggestion)
          event.accepted = true
        }
      }
    }

    PanelActionButton {
      iconText: "\uf1f8"
      tooltipText: "Use auto-detected location"
      foreground: root.foreground
      fontFamily: root.fontFamily
      enabled: !root.saving
      onClicked: root.locationClearRequested()
    }

    PanelActionButton {
      iconText: "\uf00d"
      tooltipText: "Cancel"
      foreground: root.foreground
      fontFamily: root.fontFamily
      onClicked: root.locationCancelRequested()
    }
  }

  // --------------------------------------------------------- suggestions
  ColumnLayout {
    Layout.fillWidth: true
    visible: root.editing && root.suggestions.length > 0
    spacing: 0

    Repeater {
      model: root.suggestions

      Rectangle {
        required property var modelData
        required property int index
        Layout.fillWidth: true
        Layout.preferredHeight: Style.space(26)
        implicitHeight: Style.space(26)
        radius: Theme.radius
        color: index === root.activeSuggestion ? Theme.alpha(root.foreground, 0.10) : "transparent"

        RowLayout {
          anchors.fill: parent
          anchors.leftMargin: Style.space(6)
          anchors.rightMargin: Style.space(6)
          spacing: Style.space(8)

          Text {
            text: modelData.name
            color: root.foreground
            font.family: root.fontFamily
            font.pixelSize: Style.font.body
            font.bold: true
          }

          Text {
            Layout.fillWidth: true
            text: modelData.description
            color: Theme.dim(root.foreground, 0.55)
            font.family: root.fontFamily
            font.pixelSize: Style.font.bodySmall
            elide: Text.ElideRight
          }
        }

        HoverHandler {
          cursorShape: Qt.PointingHandCursor
          onHoveredChanged: if (hovered) root.activeSuggestion = index
        }
        TapHandler {
          onTapped: root.locationCommitRequested(modelData.name, index)
        }
      }
    }
  }

  // ------------------------------------------------------- current weather
  RowLayout {
    Layout.fillWidth: true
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
}
