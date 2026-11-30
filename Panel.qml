import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "components"
import "models/CalendarModel.js" as CalendarModel
import "services"
import "styles"

// Omatoki dashboard.
//
// Composition root only: it owns the clock, month navigation, persisted
// settings and the panel lifecycle, and hands plain data to Dashboard.
// Services own weather, MPRIS and system side effects.
Panel {
  id: root

  moduleName: "io.github.compourri.omatoki"
  ipcTarget: "io.github.compourri.omatoki"
  manageIpc: false

  property var anchorItem: null
  property var hostWidget: null
  readonly property var barIdentity: hostWidget || root

  // ------------------------------------------------------------- clock state
  //
  // The clock is driven by an epoch-aligned timer rather than a wall-clock
  // tick, so the repeated hour at the end of daylight saving cannot make it
  // run twice or stall.
  property date now: new Date()
  readonly property date today: new Date(now.getFullYear(), now.getMonth(), now.getDate())
  readonly property string todayKey: CalendarModel.keyForDate(today)
  readonly property var formatLocale: Qt.locale(Commons.I18n.formatLocale)

  readonly property string barFormat: String(setting("format", "dddd HH:mm"))
  readonly property string heroTimeFormat: CalendarModel.timeFormatForBar(barFormat)
  readonly property bool clockHasSeconds: CalendarModel.clockNeedsSeconds(heroTimeFormat)
  readonly property string timeText: now.toLocaleTimeString(formatLocale, heroTimeFormat)
  readonly property string weekdayText: formatLocale.dayName(today.getDay(), Locale.LongFormat)
  readonly property string dateText: today.toLocaleDateString(formatLocale, "d MMMM yyyy")
  readonly property string weekText: "W" + CalendarModel.isoWeekLiteral(today.getFullYear(), today.getMonth(), today.getDate())

  Timer {
    id: ticker
    repeat: false
    onTriggered: {
      root.now = new Date()
      root.scheduleTick()
    }
  }

  function scheduleTick() {
    var step = root.clockHasSeconds ? 1000 : 60000
    ticker.interval = Math.max(200, CalendarModel.msUntilNextTick(Date.now(), step))
    ticker.running = root.opened
  }

  function refresh() {
    root.now = new Date()
    root.scheduleTick()
  }

  onOpenedChanged: {
    if (root.opened) {
      root.now = new Date()
      root.scheduleTick()
    } else {
      ticker.running = false
      root.editingLocation = false
      root.editingLife = false
    }
  }

  onHeroTimeFormatChanged: root.scheduleTick()

  // ---------------------------------------------------------- calendar state
  property int viewYear: today.getFullYear()
  property int viewMonth: today.getMonth()
  readonly property date viewDate: new Date(viewYear, viewMonth, 1)
  readonly property string monthTitle: viewDate.toLocaleDateString(formatLocale, "MMMM yyyy")
  readonly property int weekStart: CalendarModel.normalizedWeekStart(setting("weekStartDay", null), formatLocale.firstDayOfWeek)

  readonly property var weekdayLabels: CalendarModel.weekdayOrder(weekStart).map(function(weekday) {
    return String(formatLocale.dayName(weekday, Locale.ShortFormat)).toUpperCase()
  })

  readonly property var weeks: CalendarModel.monthGrid(viewYear, viewMonth, weekStart, todayKey)

  function goToToday() {
    root.viewYear = root.today.getFullYear()
    root.viewMonth = root.today.getMonth()
  }

  function moveMonth(delta) {
    var target = CalendarModel.stepMonth(root.viewYear, root.viewMonth, delta)
    root.viewYear = target.year
    root.viewMonth = target.month
  }

  function moveYear(delta) {
    root.moveMonth(delta * 12)
  }

  function persistSettings(values) {
    var entry = { id: root.moduleName }
    var current = root.settings || {}
    for (var key in current) {
      if (key !== "id") entry[key] = current[key]
    }
    for (var changed in values) entry[changed] = values[changed]
    root.settings = entry
    if (root.hostWidget && "settings" in root.hostWidget) root.hostWidget.settings = entry
    if (root.bar && root.bar.shell && typeof root.bar.shell.updateEntryInline === "function") {
      root.bar.shell.updateEntryInline(root.moduleName, entry)
    }
  }

  function setWeekStart(index) {
    var next = CalendarModel.normalizedWeekStart(index, root.weekStart)
    if (next === root.weekStart) return
    root.persistSettings({ weekStartDay: CalendarModel.weekStartSettingName(next) })
  }

  function toggleWeekStart() {
    root.setWeekStart(CalendarModel.toggledWeekStart(root.weekStart))
  }

  // ----------------------------------------------------------- progress state
  readonly property int birthYear: CalendarModel.parseBirthYear(setting("birthYear", 0), today.getFullYear())
  readonly property int age: CalendarModel.ageFromBirthYear(birthYear, today.getFullYear())
  readonly property int lifeExpectancy: CalendarModel.parseLifeExpectancy(setting("lifeExpectancy", 90))
  readonly property bool showLife: birthYear > 0
  readonly property int yearPercent: CalendarModel.yearProgressPercent(today.getFullYear(), today.getMonth(), today.getDate())
  readonly property int lifePercent: CalendarModel.lifeProgressPercent(age, lifeExpectancy)

  readonly property color contentForeground: bar ? bar.foreground : Commons.Color.foreground
  readonly property string contentFontFamily: bar ? bar.fontFamily : Style.font.family

  // ------------------------------------------------------------ weather state
  WeatherService {
    id: weather
    active: root.opened
    unitSetting: String(root.setting("unit", ""))
    refreshMinutes: Math.max(1, parseInt(root.setting("refreshMinutes", 15), 10) || 15)
    todayKey: root.todayKey
  }

  SystemService {
    id: system
    active: root.opened
  }

  MediaService {
    id: media
  }

  readonly property var forecastDisplay: {
    var days = weather.forecast || []
    var out = []
    for (var i = 0; i < days.length; i++) {
      var date = new Date(days[i].date + "T12:00:00")
      out.push({
        label: String(formatLocale.dayName(date.getDay(), Locale.ShortFormat)).toUpperCase(),
        icon: days[i].icon,
        max: days[i].max,
        min: days[i].min
      })
    }
    return out
  }

  property bool editingLocation: false
  property string locationEditText: ""
  property bool editingLife: false

  KeyboardPanel {
    id: panel

    anchorItem: root.anchorItem
    owner: root.barIdentity
    bar: root.bar
    open: root.opened
    centerOnBar: true
    focusTarget: keyCatcher

    contentWidth: panel.fittedContentWidth(585)
    contentHeight: panel.fittedContentHeight(dashboard.implicitHeight)

    PanelKeyCatcher {
      id: keyCatcher
      anchors.fill: parent
      blocked: root.editingLocation || root.editingLife

      onMoveRequested: function(dx, dy) {
        if (dx !== 0) root.moveMonth(dx)
        if (dy !== 0) root.moveYear(dy)
      }
      onActivateRequested: root.goToToday()
      onCloseRequested: root.close()
      onTabRequested: function(direction) { root.switchPanel(direction) }
      onTextKey: function(text) {
        if (text === "[") root.moveMonth(-1)
        else if (text === "]") root.moveMonth(1)
        else if (text === "{") root.moveYear(-1)
        else if (text === "}") root.moveYear(1)
        else if (text === "t" || text === "T") root.goToToday()
        else if (text === "w" || text === "W") root.toggleWeekStart()
      }

      Flickable {
        id: scroller
        anchors.fill: parent
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        contentWidth: width
        contentHeight: dashboard.implicitHeight
        interactive: contentHeight > height

        Dashboard {
          id: dashboard
          width: scroller.width

          timeText: root.timeText
          weekdayText: root.weekdayText
          dateText: root.dateText
          weekText: root.weekText

          year: root.today.getFullYear()
          yearPercent: root.yearPercent
          showLife: root.showLife
          lifePercent: root.lifePercent
          birthYear: root.birthYear
          lifeExpectancy: root.lifeExpectancy
          lifeEditing: root.editingLife

          monthTitle: root.monthTitle
          weekdayLabels: root.weekdayLabels
          weeks: root.weeks

          weatherLocation: weather.locationName !== "" ? weather.locationName : (weather.autoLocation ? "AUTO" : "")
          weatherCondition: weather.current ? weather.current.condition : ""
          weatherTemperature: weather.current ? weather.current.temperature : ""
          weatherUnit: weather.normalized ? weather.normalized.unit : "°C"
          weatherFeelsLike: weather.current ? weather.current.feelsLike : ""
          weatherWind: weather.current ? weather.current.wind : ""
          weatherHumidity: weather.current ? weather.current.humidity : ""
          weatherIcon: weather.current ? weather.current.icon : ""
          weatherForecast: root.forecastDisplay
          weatherStatus: weather.status

          cpu: system.cpu
          ram: system.ram
          disk: system.disk

          mediaAvailable: media.available
          mediaTitle: media.title
          mediaArtist: media.artist
          mediaArtUrl: media.artUrl
          mediaPlaying: media.playing
          mediaCanPrevious: media.canPrevious
          mediaCanNext: media.canNext

          locationEditing: root.editingLocation
          locationSaving: weather.saving
          locationSuggestions: weather.suggestions
          locationInitialText: root.locationEditText

          foreground: root.contentForeground
          fontFamily: root.contentFontFamily

          onPreviousMonth: root.moveMonth(-1)
          onNextMonth: root.moveMonth(1)
          onToggleWeekStart: root.toggleWeekStart()
          onLifeEditRequested: root.openLifeEditor()
          onLifeCommitRequested: function(birthText, expectancyText) { root.commitLife(birthText, expectancyText) }
          onLifeCancelRequested: root.closeLifeEditor()
          onLifeClearRequested: root.clearLife()
          onEditLocationRequested: root.openLocationEditor()
          onLocationQueryChanged: function(query) { weather.queueGeocode(query) }
          onLocationCommitRequested: function(text, suggestionIndex) { root.commitLocation(text, suggestionIndex) }
          onLocationCancelRequested: root.closeLocationEditor()
          onLocationClearRequested: root.clearLocation()
          onMediaPreviousRequested: media.previous()
          onMediaToggleRequested: media.toggle()
          onMediaNextRequested: media.next()
        }
      }
    }
  }

  // ---------------------------------------------------------- life progress
  function openLifeEditor() {
    if (root.editingLocation) root.closeLocationEditor()
    root.editingLife = true
  }

  function closeLifeEditor() {
    if (!root.editingLife) return
    root.editingLife = false
    Qt.callLater(function() {
      if (keyCatcher) keyCatcher.forceActiveFocus()
    })
  }

  function commitLife(birthText, expectancyText) {
    var birth = CalendarModel.parseBirthYear(birthText, root.today.getFullYear())
    var expectancy = CalendarModel.parseLifeExpectancy(expectancyText)
    if (birth !== root.birthYear || expectancy !== root.lifeExpectancy) {
      root.persistSettings({ birthYear: birth, lifeExpectancy: expectancy })
    }
    root.closeLifeEditor()
  }

  function clearLife() {
    if (root.birthYear <= 0) return
    root.persistSettings({ birthYear: 0 })
  }

  // ------------------------------------------------------- location editing
  function openLocationEditor() {
    if (root.editingLife) root.closeLifeEditor()
    weather.clearSuggestions()
    root.locationEditText = weather.configuredLocation.name !== ""
      ? weather.configuredLocation.name
      : weather.locationName
    root.editingLocation = true
  }

  function closeLocationEditor() {
    if (!root.editingLocation) return
    root.editingLocation = false
    weather.clearSuggestions()
    Qt.callLater(function() {
      if (keyCatcher) keyCatcher.forceActiveFocus()
    })
  }

  function commitLocation(text, suggestionIndex) {
    var list = weather.suggestions || []
    var picked = list[suggestionIndex] || list[0]
    if (picked) {
      weather.saveLocation(picked.name, picked.latitude, picked.longitude)
    } else {
      var name = String(text === undefined || text === null ? "" : text).replace(/^\s+|\s+$/g, "")
      weather.saveLocation(name, null, null)
    }
    root.closeLocationEditor()
  }

  function clearLocation() {
    weather.saveLocation("", null, null)
    root.closeLocationEditor()
  }
}
