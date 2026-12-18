import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import "../models/WeatherModel.js" as WeatherModel

// Weather data service.
//
// Reads Omarchy's weather.json, auto-detects a place through
// geo.omarchy.org when none is configured, and fetches an Open-Meteo
// forecast. It only runs while the panel is open: the panel binds `active`
// to its own open state.
Item {
  id: root

  visible: false
  width: 0
  height: 0

  property bool active: false
  property string unitSetting: ""
  property int refreshMinutes: 15
  property string todayKey: ""

  property var configuredLocation: WeatherModel.emptyLocation()
  property var detectedLocation: WeatherModel.emptyLocation()
  readonly property var effectiveLocation: WeatherModel.effectiveLocation(configuredLocation, detectedLocation)
  readonly property bool autoLocation: WeatherModel.isAutoLocation(configuredLocation)
  readonly property string locationName: effectiveLocation.name

  readonly property bool useImperial: WeatherModel.shouldUseImperial(unitSetting, Commons.I18n.formatLocale, effectiveLocation.country)

  property var report: null
  property var normalized: ({ current: null, forecast: [], unit: "°C" })
  property bool loading: false
  property bool detecting: false
  property bool saving: false
  property string error: ""
  property int retries: 0

  property var suggestions: []
  property string geocodePending: ""
  property string geocodeActive: ""

  readonly property string fetchScriptPath: localPath(Qt.resolvedUrl("../scripts/fetch-capped.sh"))
  readonly property int forecastMaxBytes: 262144
  readonly property int geocodeMaxBytes: 131072
  readonly property int locationMaxBytes: 4096

  readonly property var current: normalized ? normalized.current : null
  readonly property var forecast: normalized ? normalized.forecast : []
  readonly property string status: {
    if (saving) return "Saving location…"
    if (detecting) return "Locating…"
    if (loading) return "Updating…"
    return error
  }

  onActiveChanged: {
    if (active) begin()
    else end()
  }

  onUseImperialChanged: renormalize()
  onTodayKeyChanged: renormalize()

  function localPath(url) {
    var value = String(url)
    if (value.indexOf("file://") === 0) value = value.slice(7)
    return decodeURIComponent(value)
  }

  // Every network response is streamed through a hard byte cap before it
  // reaches StdioCollector, then checked again before parsing or buffering.
  function cappedCommand(timeout, maxBytes, url) {
    return ["bash", fetchScriptPath, String(timeout), String(maxBytes), url]
  }

  function responseWithin(raw, maxBytes) {
    var value = String(raw || "")
    return value !== "" && value.length <= maxBytes
  }

  function plainObject(value) {
    return !!value && typeof value === "object" && !Array.isArray(value)
  }

  function renormalize() {
    if (report) normalized = WeatherModel.normalizeForecast(report, todayKey, useImperial)
  }

  function begin() {
    error = ""
    retries = 0
    locationFile.reload()
    refreshTimer.restart()
  }

  function end() {
    refreshTimer.stop()
    retryTimer.stop()
    geocodeDebounce.stop()
    forecastProc.running = false
    locationProc.running = false
    geocodeProc.running = false
    resolveProc.running = false
    saveProc.running = false
    loading = false
    detecting = false
    saving = false
  }

  function applyConfiguredLocation(location) {
    configuredLocation = location
    if (!active) return
    if (WeatherModel.isAutoLocation(location)) detectLocation()
    else refresh()
  }

  function refresh() {
    if (!active) return
    var lat = parseFloat(String(effectiveLocation.latitude))
    var lon = parseFloat(String(effectiveLocation.longitude))
    if (isNaN(lat) || isNaN(lon)) {
      if (autoLocation) detectLocation()
      else if (String(effectiveLocation.name).replace(/^\s+|\s+$/g, "") !== "") resolveName()
      return
    }
    fetchForecast(lat, lon)
  }

  // A hand-written weather.json may carry only a name. Omarchy's own tool
  // accepts that shape, so resolve it once through Open-Meteo geocoding
  // instead of leaving the panel without weather.
  function resolveName() {
    if (!active || resolveProc.running) return
    loading = true
    resolveProc.command = cappedCommand(5, geocodeMaxBytes, WeatherModel.geocodingUrl(effectiveLocation.name))
    resolveProc.running = true
  }

  function detectLocation() {
    if (!active || locationProc.running) return
    detecting = true
    locationProc.running = true
  }

  function fetchForecast(latitude, longitude) {
    if (!active || forecastProc.running) return
    var url = WeatherModel.forecastUrl(latitude, longitude)
    if (url === "") return
    loading = true
    forecastProc.command = cappedCommand(8, forecastMaxBytes, url)
    forecastProc.running = true
  }

  function scheduleRetry() {
    loading = false
    if (retries >= 3) return
    retries++
    retryTimer.restart()
  }

  // ----------------------------------------------------------- geocoding
  function queueGeocode(query) {
    var text = String(query === undefined || query === null ? "" : query).replace(/^\s+|\s+$/g, "")
    if (text.length < 2) {
      suggestions = []
      geocodePending = ""
      geocodeDebounce.stop()
      return
    }
    geocodePending = text
    geocodeDebounce.restart()
  }

  function requestGeocode(query) {
    var text = String(query === undefined || query === null ? "" : query).replace(/^\s+|\s+$/g, "")
    if (text.length < 2) {
      suggestions = []
      return
    }
    geocodePending = text
    if (!geocodeProc.running) startGeocode()
  }

  function startGeocode() {
    if (geocodeProc.running || geocodePending.length < 2) return
    geocodeActive = geocodePending
    geocodeProc.command = cappedCommand(5, geocodeMaxBytes, WeatherModel.geocodingUrl(geocodeActive))
    geocodeProc.running = true
  }

  function clearSuggestions() {
    suggestions = []
    geocodePending = ""
    geocodeDebounce.stop()
  }

  // -------------------------------------------------------------- saving
  function saveLocation(name, latitude, longitude) {
    var text = String(name === undefined || name === null ? "" : name).replace(/^\s+|\s+$/g, "")
    saving = true
    error = ""
    if (text === "") {
      saveProc.command = ["omarchy-weather-location", "--clear"]
    } else if (latitude !== null && latitude !== undefined && longitude !== null && longitude !== undefined
               && !isNaN(parseFloat(String(latitude))) && !isNaN(parseFloat(String(longitude)))) {
      saveProc.command = ["omarchy-weather-location", "--set", text, latitude + "," + longitude]
    } else {
      saveProc.command = ["omarchy-weather-location", "--set", text]
    }
    saveProc.running = true
  }

  // ---------------------------------------------------------------- data
  FileView {
    id: locationFile
    path: Quickshell.env("HOME") + "/.local/state/omarchy/settings/weather.json"
    watchChanges: true
    printErrors: false
    onLoaded: root.applyConfiguredLocation(WeatherModel.parseLocationFile(text()))
    onLoadFailed: root.applyConfiguredLocation(WeatherModel.emptyLocation())
  }

  Process {
    id: locationProc
    command: cappedCommand(4, locationMaxBytes, "https://geo.omarchy.org/")
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        root.detecting = false
        var raw = String(text || "").trim()
        if (!root.responseWithin(raw, root.locationMaxBytes)) {
          if (root.effectiveLocation.latitude === null) root.error = "Location unavailable"
          else root.refresh()
          return
        }
        var detected = WeatherModel.parseGeoLocation(raw)
        if (!WeatherModel.isAutoLocation(detected)) {
          root.detectedLocation = detected
          root.error = ""
          root.refresh()
        } else if (root.effectiveLocation.latitude !== null) {
          root.refresh()
        } else {
          root.error = "Location unavailable"
        }
      }
    }
    onExited: function(code) {
      if (code !== 0) {
        root.detecting = false
        if (root.effectiveLocation.latitude === null) root.error = "Location unavailable"
        else root.refresh()
      }
    }
  }

  Process {
    id: forecastProc
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        var raw = String(text || "").trim()
        if (!root.responseWithin(raw, root.forecastMaxBytes)) {
          root.error = "Weather unavailable"
          root.scheduleRetry()
          return
        }
        try {
          var parsed = JSON.parse(raw)
          if (!root.plainObject(parsed)) {
            root.error = "Weather unavailable"
            root.scheduleRetry()
            return
          }
          root.report = parsed
          root.normalized = WeatherModel.normalizeForecast(parsed, root.todayKey, root.useImperial)
          root.loading = false
          root.retries = 0
          root.error = root.normalized.current ? "" : "Weather unavailable"
        } catch (error) {
          root.error = "Weather unavailable"
          root.scheduleRetry()
        }
      }
    }
    onExited: function(code) {
      if (code !== 0) {
        root.loading = false
        root.error = "Weather unavailable"
        root.scheduleRetry()
      }
    }
  }

  Timer {
    id: retryTimer
    interval: 3000
    repeat: false
    onTriggered: root.refresh()
  }

  Timer {
    id: refreshTimer
    interval: Math.max(1, root.refreshMinutes) * 60000
    repeat: true
    onTriggered: {
      if (!root.active) return
      if (root.autoLocation) root.detectLocation()
      else root.refresh()
    }
  }

  Process {
    id: geocodeProc
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        var raw = String(text || "").trim()
        var parsed = null
        if (root.responseWithin(raw, root.geocodeMaxBytes)) {
          try {
            parsed = JSON.parse(raw)
          } catch (error) {
            parsed = null
          }
        }
        if (root.plainObject(parsed)) root.suggestions = WeatherModel.parseGeocodingResults(raw)
        else root.suggestions = []
        if (root.geocodePending !== root.geocodeActive && root.geocodePending.length >= 2) {
          Qt.callLater(root.startGeocode)
        }
      }
    }
  }

  Process {
    id: resolveProc
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        var raw = String(text || "").trim()
        var parsed = null
        if (root.responseWithin(raw, root.geocodeMaxBytes)) {
          try {
            parsed = JSON.parse(raw)
          } catch (error) {
            parsed = null
          }
        }
        var results = root.plainObject(parsed) ? WeatherModel.parseGeocodingResults(raw) : []
        if (results.length > 0) {
          root.fetchForecast(results[0].latitude, results[0].longitude)
        } else {
          root.loading = false
          root.error = "Weather unavailable"
        }
      }
    }
    onExited: function(code) {
      if (code !== 0) {
        root.loading = false
        root.error = "Weather unavailable"
      }
    }
  }

  Timer {
    id: geocodeDebounce
    interval: 300
    repeat: false
    onTriggered: root.startGeocode()
  }

  Process {
    id: saveProc
    onExited: function(code) {
      root.saving = false
      if (code !== 0) {
        root.error = "Could not save location"
        return
      }
      locationFile.reload()
    }
  }
}
