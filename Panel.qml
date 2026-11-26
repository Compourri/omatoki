import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import qs.Commons
import qs.Ui
import "Model.js" as Model

// Omatoki — Unified Dashboard Panel (Time, Calendar, Weather, Media, System Monitors)
// Clean architecture with separate QML components and Qt Quick Layouts.

Panel {
    id: root
    moduleName: "io.github.compourri.omatoki"
    ipcTarget: "io.github.compourri.omatoki"
    manageIpc: false

    property var anchorItem: null
    property var hostWidget: null
    readonly property var barIdentity: hostWidget || root
    property bool opened: false

    // ----- Clock / Calendar state -----
    property date today: new Date()
    readonly property string todayKey: Model.keyForDate(today)
    property int viewYear: today.getFullYear()
    property int viewMonth: today.getMonth()
    readonly property date viewDate: new Date(viewYear, viewMonth, 1)
    readonly property bool viewingCurrentMonth: viewYear === today.getFullYear() && viewMonth === today.getMonth()
    readonly property real yearDone: Model.yearProgress(today.getFullYear(), today.getMonth(), today.getDate())
    readonly property int yearDonePercent: Model.yearProgressPercent(today.getFullYear(), today.getMonth(), today.getDate())
    readonly property real monthDone: Model.monthProgress(viewYear, viewMonth, today)
    readonly property int monthDonePercent: Model.monthProgressPercent(viewYear, viewMonth, today)
    readonly property int birthYear: Model.parseBirthYear(setting("birthYear", 0), today.getFullYear())
    readonly property int age: Model.ageFromBirthYear(birthYear, today.getFullYear())
    readonly property int lifeExpectancy: Model.parseLifeExpectancy(setting("lifeExpectancy", 0))
    readonly property real lifeDone: Model.lifeProgress(age, lifeExpectancy)
    readonly property int lifeDonePercent: Model.lifeProgressPercent(age, lifeExpectancy)
    property bool editingLife: false
    readonly property int weekStart: Model.normalizedWeekStart(setting("weekStartDay", null), Qt.locale().firstDayOfWeek)
    readonly property var labelLocale: Qt.locale("en_US")
    readonly property string nextWeekStartLabel: labelLocale.dayName(Model.toggledWeekStart(weekStart), Locale.LongFormat)
    readonly property var weekdays: Model.weekdayOrder(weekStart)
    readonly property var weeks: Model.monthGrid(viewYear, viewMonth, weekStart, todayKey)

    readonly property var _settingsDep: root.settings
    readonly property string barFormatForHero: {
        var _dep = _settingsDep
        var fromHost = hostWidget && hostWidget.activeFormat ? String(hostWidget.activeFormat) : ""
        var fromSetting = String(setting("format", "dddd HH:mm"))
        if (fromSetting !== "dddd HH:mm" || fromHost === "") return fromSetting
        return fromHost
    }
    readonly property string heroTimeFormat: {
        var f = barFormatForHero
        if (f.indexOf("h:mm") !== -1) return f.indexOf("AP") !== -1 ? "h:mm AP" : "h:mm"
        if (f.indexOf("HH:mm") !== -1) return "HH:mm"
        if (f.indexOf("HH") !== -1 && f.indexOf("mm") !== -1) return f.indexOf("AP") !== -1 ? "h:mm AP" : "HH:mm"
        if (f.indexOf("AP") !== -1) return "h:mm AP"
        return "HH:mm"
    }
    readonly property string heroDateFormat: {
        var f = barFormatForHero
        if (f === "d MMMM 'W'ww yyyy" || f === "yyyy-MM-dd HH:mm") return f.replace(/HH:mm|h:mm AP|h:mm/g, "").replace(/''yy/g, "yyyy").trim()
        return "MMMM d"
    }

    readonly property color contentForeground: bar ? bar.foreground : Color.foreground
    readonly property string contentFontFamily: bar ? bar.fontFamily : Style.font.family

    // ----- Shared open/close -----
    function open() {
        refresh()
        root.opened = true
        root.controller.show()
        locationFile.reload()
        refreshWeather()
        Qt.callLater(function() { if (root.opened) setCenterHoverRevealSuppressed(true) })
    }
    function openFromHotkey() { openedFromHotkey = true; open() }
    function close() {
        setCenterHoverRevealSuppressed(false)
        root.opened = false
        if (root.editingLife) cancelEditingLife()
        if (root.editingLocation) cancelEditingLocation()
        root.controller.hide()
    }
    function toggle() { if (root.opened) root.close(); else root.open() }
    function switchPanel(d) { if (root.bar && typeof root.bar.switchPanelFrom === "function") return root.bar.switchPanelFrom(root.barIdentity, d); return false }
    function setCenterHoverRevealSuppressed(v) {
        if (root.bar && typeof root.bar.setCenterHoverRevealSuppressed === "function") root.bar.setCenterHoverRevealSuppressed(v)
        else if (root.bar && "centerHoverRevealSuppressed" in root.bar) root.bar.centerHoverRevealSuppressed = v
    }
    function refresh() {
        root.today = new Date()
        var follow = root.viewingCurrentMonth
        if (follow) goToToday()
    }
    function goToToday() { root.viewYear = today.getFullYear(); root.viewMonth = today.getMonth() }
    function moveMonth(delta) { var n = Model.stepMonth(viewYear, viewMonth, delta); root.viewYear = n.year; root.viewMonth = n.month }
    function moveYear(delta) { moveMonth(delta * 12) }
    function persistSettings(vals) {
        var e = { id: root.moduleName }
        for (var k in root.settings) if (k !== "id") e[k] = root.settings[k]
        for (var kk in vals) e[kk] = vals[kk]
        root.settings = e
        if (root.hostWidget && "settings" in root.hostWidget) root.hostWidget.settings = e
        if (root.bar && root.bar.shell && typeof root.bar.shell.updateEntryInline === "function") root.bar.shell.updateEntryInline(root.moduleName, e)
    }
    function setWeekStart(d) { var n = Model.normalizedWeekStart(d, root.weekStart); if (n === root.weekStart) return; persistSettings({ weekStartDay: Model.weekStartSettingName(n) }) }
    function toggleWeekStart() { setWeekStart(Model.toggledWeekStart(root.weekStart)) }
    function weekdayLabel(wd) { return String(labelLocale.dayName(wd, Locale.ShortFormat)).toUpperCase() }
    function startEditingLife() {
        root.editingLife = true
        Qt.callLater(function() { bornField.text = root.birthYear > 0 ? String(root.birthYear) : ""; expectancyField.text = String(root.lifeExpectancy); bornField.selectAll(); bornField.forceActiveFocus() })
    }
    function cancelEditingLife() { root.editingLife = false; Qt.callLater(function() { if (keyCatcher) keyCatcher.forceActiveFocus() }) }
    function handleLifeKey(event, other) {
        if (event.key === Qt.Key_Escape) { cancelEditingLife(); event.accepted = true }
        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) { commitLife(); event.accepted = true }
        else if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) { other.selectAll(); other.forceActiveFocus(); event.accepted = true }
    }
    function clearLife() { if (root.birthYear <= 0) return; persistSettings({ birthYear: 0 }) }
    function commitLife() {
        var b = Model.parseBirthYear(bornField.text, today.getFullYear())
        var s = Model.parseLifeExpectancy(expectancyField.text)
        if (b !== root.birthYear || s !== root.lifeExpectancy) persistSettings({ birthYear: b, lifeExpectancy: s })
        cancelEditingLife()
    }

    // ----- Weather helpers -----
    function refreshWeather() {
        forecastRetries = 0; dailyForecastRetries = 0
        if (!forecastProc.running) forecastProc.running = true
        if (root.locationQuery === "" && !locationProc.running) locationProc.running = true
        Qt.callLater(refreshDailyForecast)
    }
    function refreshDailyForecast(src) {
        if (dailyForecastProc.running) return
        var lat = parseFloat(String(root.configuredLocationState.latitude)), lon = parseFloat(String(root.configuredLocationState.longitude))
        if (isNaN(lat) || isNaN(lon)) {
            var area = src && src.nearest_area && src.nearest_area[0] ? src.nearest_area[0] : root.areaInfo
            if (!area) return
            lat = parseFloat(String(area.latitude || "")); lon = parseFloat(String(area.longitude || ""))
        }
        if (isNaN(lat) || isNaN(lon)) return
        var url = "https://api.open-meteo.com/v1/forecast?latitude=" + encodeURIComponent(String(lat)) + "&longitude=" + encodeURIComponent(String(lon)) + "&daily=weather_code,temperature_2m_max,temperature_2m_min&current=temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code,is_day&forecast_days=4&timezone=auto"
        dailyForecastProc.command = ["curl", "-fsS", "--max-time", "5", "--max-filesize", "2097152", url]
        dailyForecastProc.running = true
    }
    function startEditingLocation() {
        editingLocation = true; savingLocation = false; savingLocationQueryStarted = false
        locationSuggestions = []; suggestionIndex = 0
        Qt.callLater(function() { locationField.text = root.configuredLocation; locationField.selectAll(); locationField.forceActiveFocus() })
    }
    function cancelEditingLocation() { editingLocation = false; savingLocation = false; savingLocationQueryStarted = false; locationSuggestions = []; geocodeDebounce.stop(); Qt.callLater(function() { if (keyCatcher) keyCatcher.forceActiveFocus() }) }
    function commitLocation() {
        var loc = Model.locationCommit(locationField.text, locationSuggestions, suggestionIndex)
        if (loc.name === "") { clearLocation(); return }
        savingLocation = true; savingLocationQueryStarted = false
        configuredLocationState = { name: loc.name, latitude: loc.latitude, longitude: loc.longitude }
        persistLocation(loc.name, loc.latitude, loc.longitude)
    }
    function clearLocation() { persistLocation("", null, null); wttrLocation = ""; cancelEditingLocation() }
    function pickSuggestion(s) { if (!s) return; savingLocation = true; savingLocationQueryStarted = false; configuredLocationState = { name: s.name, latitude: s.latitude, longitude: s.longitude }; persistLocation(s.name, s.latitude, s.longitude) }
    function finishSavingLocation() { if (savingLocation && savingLocationQueryStarted) cancelEditingLocation() }
    function persistLocation(n, lat, lon) {
        if (n && lat !== null && lon !== null) locationSaveProc.command = ["omarchy-weather-location", "--set", n, lat + "," + lon]
        else if (n) locationSaveProc.command = ["omarchy-weather-location", "--set", n]
        else locationSaveProc.command = ["omarchy-weather-location", "--clear"]
        locationSaveProc.running = true
    }
    function requestGeocode() { var q = locationField.text.trim(); if (q.length < 2) { locationSuggestions = []; return } geocodePendingQuery = q; if (!geocodeProc.running) startGeocode() }
    function startGeocode() { geocodeActiveQuery = geocodePendingQuery; geocodeProc.command = ["curl", "-fsS", "--max-time", "5", "--max-filesize", "524288", "https://geocoding-api.open-meteo.com/v1/search?name=" + encodeURIComponent(geocodeActiveQuery) + "&count=5&language=en&format=json"]; geocodeProc.running = true }
    function buildForecastDays() { return Model.buildForecastDays(report, dailyForecastReport, Qt.formatDate(new Date(), "yyyy-MM-dd")) }
    function bareTempForDay(d, k) { return Model.bareTempForDay(d, k, useImperial) }
    function dayIcon(d) { return Model.dayIcon(d) }
    function dayName(ds) { return Model.dayName(ds, function(date) { return Qt.formatDate(date, "dddd") }) }
    function formatTemp(v) { return Model.formatTemp(v, useImperial) }
    function scheduleForecastRetry() { if (forecastRetries >= 3) return; forecastRetries++; forecastRetryTimer.restart() }
    function scheduleDailyForecastRetry() { if (dailyForecastRetries >= 3) return; dailyForecastRetries++; dailyForecastRetryTimer.restart() }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
        onDateChanged: {
            if (Model.keyForDate(clock.date) === String(root.todayKey)) return
            var follow = root.viewingCurrentMonth
            root.today = clock.date
            if (follow) root.goToToday()
        }
    }

    // ----- Processes -----
    Process {
        id: forecastProc
        command: ["curl", "-fsS", "--max-time", "10", "--max-filesize", "1048576", "https://wttr.in/" + root.locationQuery + "?format=j1"]
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: {
                var raw = String(text || "").trim()
                if (!raw || raw.length > 1048576) { root.scheduleForecastRetry(); return }
                try {
                    var p = JSON.parse(raw)
                    if (!p || typeof p !== "object" || Array.isArray(p)) { root.scheduleForecastRetry(); return }
                    root.report = p
                    if (!root.hasConfiguredCoordinates) root.label = Model.provisionalCurrentIcon(p.current_condition && p.current_condition[0], root.label)
                    root.forecastRetries = 0
                    if (Model.weatherResponseCompletesSave(root.hasConfiguredCoordinates, "wttr")) root.finishSavingLocation()
                    if (isNaN(parseFloat(String(root.configuredLocationState.latitude)))) root.refreshDailyForecast(p)
                } catch (e) { root.scheduleForecastRetry() }
            }
        }
    }
    Timer { id: forecastRetryTimer; interval: 2500; onTriggered: if (!forecastProc.running) forecastProc.running = true }
    Timer { id: dailyForecastRetryTimer; interval: 2500; onTriggered: root.refreshDailyForecast(null) }
    Process {
        id: dailyForecastProc
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: {
                var raw = String(text || "").trim()
                if (!raw || raw.length > 2097152) { root.scheduleDailyForecastRetry(); return }
                try {
                    var p = JSON.parse(raw)
                    if (!p || typeof p !== "object" || Array.isArray(p)) { root.scheduleDailyForecastRetry(); return }
                    var cur = Model.openMeteoCurrentCondition(p)
                    root.dailyForecastReport = p
                    root.label = Model.currentIcon(cur, root.label)
                    root.dailyForecastRetries = 0
                    if (Model.weatherResponseCompletesSave(root.hasConfiguredCoordinates, "open-meteo")) root.finishSavingLocation()
                } catch (e) { root.scheduleDailyForecastRetry() }
            }
        }
    }
    Timer { id: geocodeDebounce; interval: 300; onTriggered: root.requestGeocode() }
    Process {
        id: locationSaveProc
        onExited: function(code) {
            if (code !== 0 || !root.savingLocation) return
            locationFile.reload()
            if (!root.savingLocationQueryStarted) {
                root.savingLocationQueryStarted = true
                root.forecastRetries = 0; root.dailyForecastRetries = 0
                forecastProc.running = false; dailyForecastProc.running = false
                Qt.callLater(root.refreshWeather)
            }
        }
    }
    Process {
        id: locationProc
        command: ["curl", "-fsS", "--max-time", "4", "--max-filesize", "16384", "https://wttr.in/?format=%l"]
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: {
                var r = String(text || "").trim()
                if (!r || r.length > 16384) return
                root.wttrLocation = r.split(",")[0]
            }
        }
    }
    Timer { id: refreshTimer; interval: root.refreshMinutes * 60 * 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.refreshWeather() }

    IpcHandler {
        target: root.ipcTarget
        function open(): void { root.openFromHotkey() }
        function close(): void { root.close() }
        function show(): void { root.openFromHotkey() }
        function hide(): void { root.close() }
        function toggle(): void { root.toggle() }
        function edit(): void { root.openFromHotkey(); root.startEditingLocation() }
    }

    KeyboardPanel {
        id: panel
        anchorItem: root.anchorItem
        owner: root.barIdentity
        bar: root.bar
        open: root.opened
        centerOnBar: true
        focusTarget: keyCatcher
        // Use responsive content width – the fitted width from the theme system
        contentWidth: panel.fittedContentWidth(Style.space(580))
        contentHeight: panel.fittedContentHeight(omatokiColumn.implicitHeight)

        PanelKeyCatcher {
            id: keyCatcher
            anchors.fill: parent
            blocked: root.editingLife || root.editingLocation
            onMoveRequested: function(dx, dy) { if (dx !== 0) root.moveMonth(dx); if (dy !== 0) root.moveYear(dy) }
            onActivateRequested: root.goToToday()
            onCloseRequested: root.close()
            onTabRequested: function(d) { root.switchPanel(d) }
            onTextKey: function(t) {
                if (t === "[") root.moveMonth(-1); else if (t === "]") root.moveMonth(1)
                else if (t === "{") root.moveYear(-1); else if (t === "}") root.moveYear(1)
                else if (t === "t" || t === "T") root.goToToday()
                else if (t === "w" || t === "W") root.toggleWeekStart()
            }

            Flickable {
                id: omatokiScroll
                anchors.fill: parent
                // Content width driven by the column natural content or grid width,
                // whichever is larger, and the Flickable clips when content exceeds the panel.
                contentWidth: Math.max(omatokiScroll.width - root.contentPad * 2, root.gridNaturalWidth)
                contentHeight: omatokiColumn.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                interactive: contentHeight > height || contentWidth > width

                Column {
                    id: omatokiColumn
                    Layout.minimumWidth: Style.space(40)
                    Layout.preferredWidth: Math.max(omatokiScroll.width - root.contentPad * 2, root.gridNaturalWidth)
                    Layout.maximumWidth: parent.width
                    Layout.x: root.contentPad
                    // Content width is now driven by the panel's fitted width minus insets.
                    // The column itself sizes to its natural content or the grid width,
                    // whichever is larger, and the Flickable clips when content exceeds the panel.
                    spacing: Style.space(14)

                    // ------------------------------------------------------
                    // 1. HEADER – clock and date side by side
                    // ------------------------------------------------------
                    Header {
                        // Height is driven by the clock/date content, no fixed pixel dimension.
                        // Layout height is automatically determined by the tallest child.
                    }

                    // ------------------------------------------------------
                    // 2. PROGRESS – year and life (memento mori) progress
                    // ------------------------------------------------------
                    Progress {
                        // Height is content-driven; additional vertical space uses sensible spacing
                        // between sections, not by stretching internal contents.
                    }

                    // ------------------------------------------------------
                    // 3. CALENDAR – monthly grid with navigation
                    // ------------------------------------------------------
                    Calendar {
                        // Fixed structure: month navigation → weekday headings → six calendar rows
                        // Navigation is above the calendar grid.
                        // Height driven by 6-row grid + nav + headings, no vertical stretching.
                    }

                    // ------------------------------------------------------
                    // 4. WEATHER – current conditions + 4-day forecast (side-by-side)
                    // ------------------------------------------------------
                    // Side-by-side at 585px reference width, NO stacking breakpoint below 620px.
                    // Use compact responsive forecast columns and adjust internal spacing first.
                    Weather {
                        // Weather section properties handled internally
                    }

                    // ------------------------------------------------------
                    // 5. MEDIA PLAYER – MPRIS integration and playback controls
                    // ------------------------------------------------------
                    MediaPlayer {
                        // Artwork, metadata, playback controls
                        // Height content-driven, no unnecessary vertical stretching
                    }

                    // ------------------------------------------------------
                    // 6. SYSTEM MONITORS – CPU, RAM, Disk footer
                    // ------------------------------------------------------
                    SystemMonitor {
                        // Three equal columns with icon, label, progress bar
                        // Polls only while panel is open
                    }
                }
            }
        }
    }
}