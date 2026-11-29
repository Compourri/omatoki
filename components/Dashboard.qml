import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons
import "../styles"

// The six dashboard sections in one presentational column. Panel.qml feeds it
// live state; the preview harness feeds it fixtures. Both therefore validate
// exactly the same layout.
ColumnLayout {
  id: root

  // Header
  property string timeText: "--:--"
  property string weekdayText: ""
  property string dateText: ""
  property string weekText: ""

  // Progress
  property int year: new Date().getFullYear()
  property int yearPercent: 0
  property bool showLife: false
  property int lifePercent: 0
  property int birthYear: 0
  property int lifeExpectancy: 90
  property bool lifeEditing: false

  // Calendar
  property string monthTitle: ""
  property var weekdayLabels: []
  property var weeks: []

  // Weather
  property string weatherLocation: ""
  property string weatherCondition: ""
  property string weatherTemperature: ""
  property string weatherUnit: "°C"
  property string weatherFeelsLike: ""
  property string weatherWind: ""
  property string weatherHumidity: ""
  property string weatherIcon: ""
  property var weatherForecast: []
  property string weatherStatus: ""

  // Weather location editor
  property bool locationEditing: false
  property bool locationSaving: false
  property var locationSuggestions: []
  property string locationInitialText: ""

  // Media
  property bool mediaAvailable: false
  property string mediaTitle: ""
  property string mediaArtist: ""
  property string mediaArtUrl: ""
  property bool mediaPlaying: false
  property bool mediaCanPrevious: false
  property bool mediaCanNext: false

  // System
  property int cpu: 0
  property int ram: 0
  property int disk: 0

  // Shared presentation
  property color foreground: Commons.Color.foreground
  property string fontFamily: Style.font.family

  signal previousMonth()
  signal nextMonth()
  signal toggleWeekStart()
  signal lifeEditRequested()
  signal lifeCommitRequested(string birthText, string expectancyText)
  signal lifeCancelRequested()
  signal lifeClearRequested()
  signal editLocationRequested()
  signal locationQueryChanged(string query)
  signal locationCommitRequested(string text, int suggestionIndex)
  signal locationCancelRequested()
  signal locationClearRequested()
  signal mediaPreviousRequested()
  signal mediaToggleRequested()
  signal mediaNextRequested()

  spacing: Theme.gap

  Header {
    Layout.fillWidth: true
    timeText: root.timeText
    weekdayText: root.weekdayText
    dateText: root.dateText
    weekText: root.weekText
    foreground: root.foreground
    fontFamily: root.fontFamily
    onToggleWeekStart: root.toggleWeekStart()
  }

  Progress {
    Layout.fillWidth: true
    year: root.year
    yearPercent: root.yearPercent
    showLife: root.showLife
    lifePercent: root.lifePercent
    birthYear: root.birthYear
    lifeExpectancy: root.lifeExpectancy
    editingLife: root.lifeEditing
    foreground: root.foreground
    fontFamily: root.fontFamily
    onLifeEditRequested: root.lifeEditRequested()
    onLifeCommitRequested: function(birthText, expectancyText) { root.lifeCommitRequested(birthText, expectancyText) }
    onLifeCancelRequested: root.lifeCancelRequested()
    onLifeClearRequested: root.lifeClearRequested()
  }

  Calendar {
    Layout.fillWidth: true
    monthTitle: root.monthTitle
    weekdayLabels: root.weekdayLabels
    weeks: root.weeks
    foreground: root.foreground
    fontFamily: root.fontFamily
    onPreviousMonth: root.previousMonth()
    onNextMonth: root.nextMonth()
    onToggleWeekStart: root.toggleWeekStart()
  }

  Weather {
    Layout.fillWidth: true
    location: root.weatherLocation
    condition: root.weatherCondition
    temperature: root.weatherTemperature
    unit: root.weatherUnit
    feelsLike: root.weatherFeelsLike
    wind: root.weatherWind
    humidity: root.weatherHumidity
    icon: root.weatherIcon
    forecast: root.weatherForecast
    status: root.weatherStatus
    foreground: root.foreground
    fontFamily: root.fontFamily
    editing: root.locationEditing
    saving: root.locationSaving
    suggestions: root.locationSuggestions
    initialText: root.locationInitialText
    onEditLocationRequested: root.editLocationRequested()
    onLocationQueryChanged: function(query) { root.locationQueryChanged(query) }
    onLocationCommitRequested: function(text, suggestionIndex) { root.locationCommitRequested(text, suggestionIndex) }
    onLocationCancelRequested: root.locationCancelRequested()
    onLocationClearRequested: root.locationClearRequested()
  }

  Media {
    Layout.fillWidth: true
    available: root.mediaAvailable
    title: root.mediaTitle
    artist: root.mediaArtist
    artUrl: root.mediaArtUrl
    playing: root.mediaPlaying
    canPrevious: root.mediaCanPrevious
    canNext: root.mediaCanNext
    foreground: root.foreground
    fontFamily: root.fontFamily
    onPreviousRequested: root.mediaPreviousRequested()
    onToggleRequested: root.mediaToggleRequested()
    onNextRequested: root.mediaNextRequested()
  }

  SystemMeters {
    Layout.fillWidth: true
    cpu: root.cpu
    ram: root.ram
    disk: root.disk
    foreground: root.foreground
    fontFamily: root.fontFamily
  }
}
