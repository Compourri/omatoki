const test = require("node:test")
const assert = require("node:assert/strict")
const Weather = require("../models/WeatherModel.js")
const fs = require("node:fs")
const path = require("node:path")

function fixture(name) {
  return fs.readFileSync(path.join(__dirname, "fixtures", name), "utf8")
}

test("location files keep Omarchy's schema", () => {
  const location = Weather.parseLocationFile('{"name":"Melbourne","latitude":-37.81,"longitude":144.96}')
  assert.equal(location.name, "Melbourne")
  assert.equal(location.latitude, -37.81)
  assert.equal(location.longitude, 144.96)
  assert.equal(location.country, "")

  const detected = Weather.parseGeoLocation(fixture("geo-omarchy.json"))
  assert.equal(detected.name, "Westonaria")
  assert.equal(detected.country, "ZA")
  assert.equal(detected.latitude, -26.31905)
})

test("malformed and empty location files mean auto-detect", () => {
  assert.equal(Weather.isAutoLocation(Weather.parseLocationFile("")), true)
  assert.equal(Weather.isAutoLocation(Weather.parseLocationFile("nope")), true)
  assert.equal(Weather.isAutoLocation(Weather.parseLocationFile("{}")), true)
  assert.equal(Weather.isAutoLocation(Weather.parseLocationFile('{"name":"Malibu"}')), false)
})

test("geocoding results include country data", () => {
  const results = Weather.parseGeocodingResults(fixture("geocoding.json"))
  assert.equal(results.length, 2)
  assert.equal(results[0].name, "Melbourne")
  assert.equal(results[0].countryCode, "AU")
  assert.equal(results[0].description, "Victoria, Australia")
})

test("forecast URL asks for five days and exact coordinates", () => {
  const url = Weather.forecastUrl(-37.81, 144.96)
  assert.match(url, /forecast_days=5/)
  assert.match(url, /latitude=-37.81/)
  assert.match(url, /longitude=144.96/)
  assert.equal(Weather.forecastUrl("nope", 1), "")
})

test("normalization returns current data and exactly four future days", () => {
  const report = JSON.parse(fixture("open-meteo-forecast.json"))
  const normalized = Weather.normalizeForecast(report, "2026-11-27", false)
  assert.equal(normalized.unit, "°C")
  assert.equal(normalized.current.temperature, "13")
  assert.equal(normalized.current.unit, "°C")
  assert.equal(normalized.current.feelsLike, "12°C")
  assert.equal(normalized.current.wind, "10 km/h")
  assert.equal(normalized.current.humidity, "95%")
  assert.notEqual(normalized.current.icon, "")
  assert.equal(normalized.current.condition, "Overcast")
  assert.equal(normalized.forecast.length, 4)
  assert.equal(normalized.forecast[0].date, "2026-11-28")
  assert.equal(normalized.forecast[0].max, "20°")
  assert.equal(normalized.forecast[0].min, "9°")
  assert.equal(normalized.forecast[3].date, "2026-12-01")
})

test("imperial normalization converts every reading", () => {
  const report = JSON.parse(fixture("open-meteo-forecast.json"))
  const normalized = Weather.normalizeForecast(report, "2026-11-27", true)
  assert.equal(normalized.unit, "°F")
  assert.equal(normalized.current.temperature, "56")
  assert.equal(normalized.current.feelsLike, "54°F")
  assert.equal(normalized.current.wind, "6 mph")
  assert.equal(normalized.forecast[0].max, "67°")
})

test("unit selection prefers explicit setting, then country, then locale", () => {
  assert.equal(Weather.shouldUseImperial("imperial", "en_GB", "GB"), true)
  assert.equal(Weather.shouldUseImperial("metric", "en_US", "US"), false)
  assert.equal(Weather.shouldUseImperial("", "en_GB", "US"), true)
  assert.equal(Weather.shouldUseImperial("", "en_US", "ZA"), false)
  assert.equal(Weather.shouldUseImperial("", "en_US", ""), true)
  assert.equal(Weather.shouldUseImperial("", "de_DE", ""), false)
})

test("missing weather data normalizes without throwing", () => {
  const empty = Weather.normalizeForecast({}, "2026-11-27", false)
  assert.equal(empty.current, null)
  assert.deepEqual(empty.forecast, [])
  assert.equal(Weather.normalizeForecast(null, "", false).current, null)
})

test("WMO codes map to non-empty glyphs", () => {
  for (const code of [0, 1, 2, 3, 45, 51, 61, 63, 71, 80, 95, 99, 999]) {
    assert.notEqual(Weather.iconForOpenMeteoCode(code, false), "")
  }
  assert.notEqual(Weather.iconForOpenMeteoCode(0, true), Weather.iconForOpenMeteoCode(0, false))
})

test("WMO codes map to readable condition labels", () => {
  assert.equal(Weather.conditionForCode(0), "Clear sky")
  assert.equal(Weather.conditionForCode(2), "Partly cloudy")
  assert.equal(Weather.conditionForCode(3), "Overcast")
  assert.equal(Weather.conditionForCode(45), "Fog")
  assert.equal(Weather.conditionForCode(61), "Light rain")
  assert.equal(Weather.conditionForCode(75), "Snow")
  assert.equal(Weather.conditionForCode(95), "Thunderstorm")
  assert.equal(Weather.conditionForCode(999), "Cloudy")
})
