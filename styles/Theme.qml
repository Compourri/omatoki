// Lightweight derived tokens for Omatoki.
//
// Palette, typography and spacing come straight from Omarchy's singletons,
// so the panel inherits the active theme automatically. Components receive
// the bar's foreground colour as a property and use the helpers below for
// the translucencies and accents derived from it.
pragma Singleton
import QtQuick
import qs.Commons
import qs.Commons as Commons

QtObject {
  // Rhythm. Every value is theme-scaled through Style.space().
  readonly property int gap: Style.space(14)
  readonly property int sectionGap: Style.space(16)
  readonly property int innerGap: Style.space(6)

  readonly property int radius: Style.cornerRadius
  readonly property int dayCellHeight: Style.space(30)

  // Palette roles. Bindings to Color follow live theme changes.
  readonly property color accent: Commons.Color.accent
  readonly property color urgent: Commons.Color.urgent

  function alpha(color, value) {
    return Qt.rgba(color.r, color.g, color.b, value)
  }

  // Muted text that still tracks the bar's own foreground.
  function dim(color, alpha) {
    return alpha === undefined ? Qt.rgba(color.r, color.g, color.b, 0.55)
                               : Qt.rgba(color.r, color.g, color.b, alpha)
  }

  // The unfilled part of a progress track.
  function track(color) {
    return Qt.rgba(color.r, color.g, color.b, 0.14)
  }

  // A very quiet surface for hovered rows and nested blocks.
  function surface(color) {
    return Qt.rgba(color.r, color.g, color.b, 0.06)
  }
}
