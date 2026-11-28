// Pure weather data handling: location files, geocoding, Open-Meteo
// normalization, units, and WMO code to glyph mapping.
//
// The same guarded export block used by CalendarModel.js keeps this file
// callable from Node tests while QML imports the functions directly.

var EMPTY_LOCATION = { name: "", latitude: null, longitude: null, country: "" }

function emptyLocation() {
  return { name: "", latitude: null, longitude: null, country: "" }
}

function trimText(value) {
  return String(value === undefined || value === null ? "" : value).replace(/^\s+|\s+$/g, "")
}

function parseLocationFile(raw) {
  var unset = emptyLocation()
  try {
    var data = JSON.parse(String(raw || ""))
    if (!data || typeof data !== "object" || Array.isArray(data)) return unset
    var latitude = parseFloat(data.latitude)
    var longitude = parseFloat(data.longitude)
    var hasCoordinates = !isNaN(latitude) && !isNaN(longitude)
    return {
      name: typeof data.name === "string" ? trimText(data.name) : "",
      latitude: hasCoordinates ? latitude : null,
      longitude: hasCoordinates ? longitude : null,
      country: typeof data.country === "string" ? trimText(data.country) : ""
    }
  } catch (error) {
    return unset
  }
}

function parseGeoLocation(raw) {
  return parseLocationFile(raw)
}

function isAutoLocation(location) {
  var value = location || {}
  return trimText(value.name) === ""
    && (value.latitude === null || value.latitude === undefined)
    && (value.longitude === null || value.longitude === undefined)
}

function effectiveLocation(configured, detected) {
  return isAutoLocation(configured) && detected ? detected : configured
}

function parseGeocodingResults(raw) {
  try {
    var data = JSON.parse(String(raw || "{}"))
    var results = data.results
    if (!results || !results.length) return []
    var out = []
    for (var i = 0; i < results.length; i++) {
      var result = results[i]
      if (!result || !result.name || result.latitude === undefined || result.longitude === undefined) continue
      var region = [result.admin1, result.country].filter(function(part) { return !!part }).join(", ")
      out.push({
        name: String(result.name),
        description: region,
        latitude: result.latitude,
        longitude: result.longitude,
        country: typeof result.country === "string" ? result.country : "",
        countryCode: typeof result.country_code === "string" ? result.country_code : ""
      })
    }
    return out
  } catch (error) {
    return []
  }
}

function geocodingUrl(query) {
  return "https://geocoding-api.open-meteo.com/v1/search?name="
    + encodeURIComponent(trimText(query))
    + "&count=5&language=en&format=json"
}

function forecastUrl(latitude, longitude) {
  var lat = parseFloat(String(latitude))
  var lon = parseFloat(String(longitude))
  if (isNaN(lat) || isNaN(lon)) return ""
  return "https://api.open-meteo.com/v1/forecast"
    + "?latitude=" + encodeURIComponent(String(lat))
    + "&longitude=" + encodeURIComponent(String(lon))
    + "&daily=weather_code,temperature_2m_max,temperature_2m_min"
    + "&current=temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code,is_day"
    + "&forecast_days=5"
    + "&timezone=auto"
}

function roundedTemp(value) {
  if (value === undefined || value === null || value === "") return ""
  var number = parseFloat(String(value))
  return isNaN(number) ? "" : String(Math.round(number))
}

function celsiusToFahrenheit(value) {
  if (value === undefined || value === null || value === "") return ""
  var number = parseFloat(String(value))
  return isNaN(number) ? "" : (number * 9 / 5) + 32
}

function formatTemp(value, imperial) {
  if (value === undefined || value === null || value === "") return ""
  return value + "°" + (imperial ? "F" : "C")
}

function normalizedUnit(value) {
  return trimText(value).toLowerCase()
}

function localeUsesImperial(localeName) {
  var locale = String(localeName || "").replace(".", "_")
  return /^en[_-]US($|[_.-])/.test(locale)
    || /^en[_-]LR($|[_.-])/.test(locale)
    || /^my($|[_.-])/.test(locale)
}

function countryUsesImperial(country) {
  var value = trimText(country).toLowerCase()
  if (value === "") return null
  if (value === "us" || value === "usa" || value === "united states"
    || value === "united states of america") return true
  if (value === "lr" || value === "liberia") return true
  if (value === "mm" || value === "myanmar" || value === "burma") return true
  return false
}

function shouldUseImperial(unit, localeName, country) {
  var configured = normalizedUnit(unit)
  if (configured === "imperial") return true
  if (configured === "metric") return false
  var byCountry = countryUsesImperial(country)
  if (byCountry !== null) return byCountry
  return localeUsesImperial(localeName)
}

// WMO weather codes used by Open-Meteo, mapped to the Nerd Font weather
// glyphs Omarchy already uses. The codepoints are written as escapes so the
// source stays plain ASCII and survives any editor encoding.
function iconForCode(code, night) {
  var value = parseInt(String(code === undefined || code === null ? "0" : code), 10)
  switch (value) {
    case 113: return night ? "\ue32b" : "\ue30d"
    case 116: return night ? "\ue32e" : "\ue302"
    case 119:
    case 122: return "\ue33d"
    case 143:
    case 248:
    case 260: return night ? "\ue346" : "\ue313"
    case 176:
    case 263:
    case 353: return night ? "\ue333" : "\ue308"
    case 179:
    case 227:
    case 230:
    case 323:
    case 326:
    case 368: return night ? "\ue327" : "\ue30a"
    case 182:
    case 185:
    case 281:
    case 284:
    case 311:
    case 314:
    case 317:
    case 320:
    case 350:
    case 362:
    case 365:
    case 374:
    case 377: return "\ue3ad"
    case 200:
    case 386:
    case 389:
    case 392:
    case 395: return "\ue31d"
    case 266:
    case 293:
    case 296:
    case 299:
    case 302:
    case 305:
    case 308:
    case 356:
    case 359: return "\ue318"
    case 329:
    case 332:
    case 335:
    case 338:
    case 371: return "\ue31a"
    default: return "\ue33d"
  }
}

function iconForOpenMeteoCode(code, night) {
  var value = parseInt(String(code === undefined || code === null ? "0" : code), 10)
  if (value === 0) return iconForCode(113, night)
  if (value === 1 || value === 2) return iconForCode(116, night)
  if (value === 3) return iconForCode(119, night)
  if (value === 45 || value === 48) return iconForCode(143, night)
  if (value === 51 || value === 53 || value === 55 || value === 56 || value === 57 || value === 61) {
    return iconForCode(266, night)
  }
  if (value === 63 || value === 65 || value === 66 || value === 67
    || value === 80 || value === 81 || value === 82) {
    return iconForCode(308, night)
  }
  if (value === 71 || value === 73 || value === 75 || value === 77
    || value === 85 || value === 86) {
    return iconForCode(338, night)
  }
  if (value === 95 || value === 96 || value === 99) return iconForCode(389, night)
  return iconForCode(119, night)
}

// Short English description for a WMO weather code. Kept here rather than in
// the QML so it can be tested and reused by the bar icon.
function conditionForCode(code) {
  var value = parseInt(String(code === undefined || code === null ? "0" : code), 10)
  if (value === 0) return "Clear sky"
  if (value === 1) return "Mainly clear"
  if (value === 2) return "Partly cloudy"
  if (value === 3) return "Overcast"
  if (value === 45 || value === 48) return "Fog"
  if (value === 51 || value === 53 || value === 55) return "Drizzle"
  if (value === 56 || value === 57) return "Freezing drizzle"
  if (value === 61 || value === 80) return "Light rain"
  if (value === 63 || value === 81) return "Rain"
  if (value === 65 || value === 82) return "Heavy rain"
  if (value === 66 || value === 67) return "Freezing rain"
  if (value === 71 || value === 85) return "Light snow"
  if (value === 73 || value === 75 || value === 86) return "Snow"
  if (value === 77) return "Snow grains"
  if (value === 95) return "Thunderstorm"
  if (value === 96 || value === 99) return "Thunderstorm with hail"
  return "Cloudy"
}


function isFutureForecastDate(dateString, todayString) {
  if (!dateString) return false
  var today = String(todayString || "").slice(0, 10)
  if (today === "") return true
  return String(dateString).slice(0, 10) > today
}

function openMeteoForecastDays(report, todayKey) {
  var daily = report && report.daily ? report.daily : null
  if (!daily || !daily.time) return []
  var out = []
  for (var i = 0; i < daily.time.length && out.length < 4; i++) {
    var date = daily.time[i]
    if (!isFutureForecastDate(date, todayKey)) continue
    var maxC = daily.temperature_2m_max ? daily.temperature_2m_max[i] : ""
    var minC = daily.temperature_2m_min ? daily.temperature_2m_min[i] : ""
    out.push({
      date: date,
      maxtempC: roundedTemp(maxC),
      mintempC: roundedTemp(minC),
      maxtempF: roundedTemp(celsiusToFahrenheit(maxC)),
      mintempF: roundedTemp(celsiusToFahrenheit(minC)),
      code: daily.weather_code ? daily.weather_code[i] : null
    })
  }
  return out
}

function openMeteoCurrentCondition(report) {
  var current = report && report.current ? report.current : null
  if (!current || current.temperature_2m === undefined || current.temperature_2m === null) return null
  return {
    tempC: roundedTemp(current.temperature_2m),
    tempF: roundedTemp(celsiusToFahrenheit(current.temperature_2m)),
    feelsC: roundedTemp(current.apparent_temperature),
    feelsF: roundedTemp(celsiusToFahrenheit(current.apparent_temperature)),
    windKmph: roundedTemp(current.wind_speed_10m),
    windMph: roundedTemp(parseFloat(String(current.wind_speed_10m)) * 0.621371),
    humidity: roundedTemp(current.relative_humidity_2m),
    code: current.weather_code,
    isDay: current.is_day
  }
}

function normalizeForecast(report, todayKey, imperial) {
  var unit = imperial ? "°F" : "°C"
  var rawCurrent = openMeteoCurrentCondition(report)
  var current = null
  if (rawCurrent) {
    current = {
      temperature: imperial ? rawCurrent.tempF : rawCurrent.tempC,
      unit: unit,
      feelsLike: formatTemp(imperial ? rawCurrent.feelsF : rawCurrent.feelsC, imperial),
      wind: (imperial ? rawCurrent.windMph + " mph" : rawCurrent.windKmph + " km/h"),
      humidity: rawCurrent.humidity === "" ? "" : rawCurrent.humidity + "%",
      icon: iconForOpenMeteoCode(rawCurrent.code, Number(rawCurrent.isDay) === 0),
      condition: conditionForCode(rawCurrent.code),
      code: rawCurrent.code
    }
  }

  var rawDays = openMeteoForecastDays(report, todayKey)
  var forecast = []
  for (var i = 0; i < rawDays.length; i++) {
    var day = rawDays[i]
    forecast.push({
      date: day.date,
      max: (imperial ? day.maxtempF : day.maxtempC) + "°",
      min: (imperial ? day.mintempF : day.mintempC) + "°",
      icon: iconForOpenMeteoCode(day.code, false),
      condition: conditionForCode(day.code),
      code: day.code
    })
  }

  return { current: current, forecast: forecast, unit: unit }
}

if (typeof module !== "undefined" && module.exports) {
  module.exports = {
    EMPTY_LOCATION: EMPTY_LOCATION,
    emptyLocation: emptyLocation,
    parseLocationFile: parseLocationFile,
    parseGeoLocation: parseGeoLocation,
    isAutoLocation: isAutoLocation,
    effectiveLocation: effectiveLocation,
    parseGeocodingResults: parseGeocodingResults,
    geocodingUrl: geocodingUrl,
    forecastUrl: forecastUrl,
    roundedTemp: roundedTemp,
    celsiusToFahrenheit: celsiusToFahrenheit,
    formatTemp: formatTemp,
    normalizedUnit: normalizedUnit,
    localeUsesImperial: localeUsesImperial,
    countryUsesImperial: countryUsesImperial,
    shouldUseImperial: shouldUseImperial,
    iconForCode: iconForCode,
    iconForOpenMeteoCode: iconForOpenMeteoCode,
    conditionForCode: conditionForCode,
    isFutureForecastDate: isFutureForecastDate,
    openMeteoForecastDays: openMeteoForecastDays,
    openMeteoCurrentCondition: openMeteoCurrentCondition,
    normalizeForecast: normalizeForecast
  }
}
