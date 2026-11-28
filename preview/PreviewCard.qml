import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons
import "components"
import "models/CalendarModel.js" as CalendarModel
import "models/WeatherModel.js" as WeatherModel
import "styles"

// A panel-sized card with fixtures, used only by the preview harness.
// It mounts the same Dashboard component as the real panel, so the preview
// validates the production layout at each supported size.
Rectangle {
  id: root

  property int panelWidth: 585
  property int panelHeight: 862
  property date demoDate: new Date()

  width: panelWidth
  height: panelHeight
  radius: Theme.radius
  color: Commons.Color.popups.background
  border.width: 1
  border.color: Theme.alpha(Commons.Color.foreground, 0.18)
  clip: true

  readonly property var formatLocale: Qt.locale(I18n.formatLocale)
  readonly property int weekStart: CalendarModel.normalizedWeekStart(null, formatLocale.firstDayOfWeek)
  readonly property var weekdayLabels: CalendarModel.weekdayOrder(weekStart).map(function(weekday) {
    return String(formatLocale.dayName(weekday, Locale.ShortFormat)).toUpperCase()
  })
  readonly property var weeks: CalendarModel.monthGrid(
    demoDate.getFullYear(),
    demoDate.getMonth(),
    weekStart,
    CalendarModel.keyForDate(demoDate)
  )

  readonly property var demoForecast: {
    var codes = [2, 61, 0, 71]
    var out = []
    for (var i = 1; i <= 4; i++) {
      var day = new Date(demoDate.getFullYear(), demoDate.getMonth(), demoDate.getDate() + i)
      out.push({
        label: String(formatLocale.dayName(day.getDay(), Locale.ShortFormat)).toUpperCase(),
        icon: WeatherModel.iconForOpenMeteoCode(codes[i - 1], false),
        max: (20 - i) + "°",
        min: (9 + i) + "°"
      })
    }
    return out
  }

  Flickable {
    id: scroller
    anchors.fill: parent
    anchors.margins: Style.spacing.popupPadding
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    contentWidth: width
    contentHeight: dashboard.implicitHeight
    interactive: contentHeight > height

    Dashboard {
      id: dashboard
      width: scroller.width

      timeText: root.demoDate.toLocaleTimeString(root.formatLocale, "HH:mm")
      weekdayText: root.formatLocale.dayName(root.demoDate.getDay(), Locale.LongFormat)
      dateText: root.demoDate.toLocaleDateString(root.formatLocale, "d MMMM yyyy")
      weekText: "W" + CalendarModel.isoWeekLiteral(root.demoDate.getFullYear(), root.demoDate.getMonth(), root.demoDate.getDate())

      year: root.demoDate.getFullYear()
      yearPercent: CalendarModel.yearProgressPercent(root.demoDate.getFullYear(), root.demoDate.getMonth(), root.demoDate.getDate())
      showLife: true
      lifePercent: 34

      monthTitle: root.demoDate.toLocaleDateString(root.formatLocale, "MMMM yyyy")
      weekdayLabels: root.weekdayLabels
      weeks: root.weeks

      weatherLocation: "Melbourne"
      weatherCondition: "Overcast"
      weatherTemperature: "13"
      weatherUnit: "°C"
      weatherFeelsLike: "12°C"
      weatherWind: "10 km/h"
      weatherHumidity: "95%"
      weatherIcon: WeatherModel.iconForOpenMeteoCode(3, false)
      weatherForecast: root.demoForecast

      mediaAvailable: true
      mediaTitle: "Nocturne in E-flat major, Op. 9 No. 2"
      mediaArtist: "Frédéric Chopin"
      mediaPlaying: true
      mediaCanPrevious: true
      mediaCanNext: true

      cpu: 24
      ram: 41
      disk: 63
    }
  }
}
