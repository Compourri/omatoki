// Pure parsing for the system monitor. QML imports the functions directly;
// Node tests require() the same file through the guarded export block.

function clampPercent(value) {
  var number = Number(value)
  if (!isFinite(number)) return 0
  return Math.max(0, Math.min(100, Math.round(number)))
}

// /proc/stat, first line:
// cpu  user nice system idle iowait irq softirq steal guest guest_nice
function parseStatLine(line) {
  try {
    var parts = String(line || "").trim().split(/\s+/)
    if (parts[0] !== "cpu") return null
    var user = parseInt(parts[1], 10) || 0
    var nice = parseInt(parts[2], 10) || 0
    var system = parseInt(parts[3], 10) || 0
    var idle = parseInt(parts[4], 10) || 0
    var iowait = parseInt(parts[5], 10) || 0
    var irq = parseInt(parts[6], 10) || 0
    var softirq = parseInt(parts[7], 10) || 0
    var steal = parseInt(parts[8], 10) || 0
    return {
      idle: idle + iowait,
      total: user + nice + system + idle + iowait + irq + softirq + steal
    }
  } catch (error) {
    return null
  }
}

function cpuPercent(previous, current) {
  if (!previous || !current) return 0
  var idleDelta = current.idle - previous.idle
  var totalDelta = current.total - previous.total
  if (totalDelta <= 0) return 0
  return clampPercent(100 * (1 - idleDelta / totalDelta))
}

function parseMemInfo(raw) {
  try {
    var lines = String(raw || "").split("\n")
    var total = 0
    var available = 0
    for (var i = 0; i < lines.length; i++) {
      var parts = lines[i].split(":")
      if (parts.length < 2) continue
      var key = parts[0].trim()
      var value = parseInt(parts[1].trim().split(/\s+/)[0], 10)
      if (key === "MemTotal") total = value
      else if (key === "MemAvailable") available = value
    }
    if (total <= 0 || !isFinite(available)) return 0
    return clampPercent(((total - available) / total) * 100)
  } catch (error) {
    return 0
  }
}

// df -P <mount> output. The mount point is the last column; capacity is the
// column before it.
function parseDiskInfo(raw) {
  try {
    var lines = String(raw || "").split("\n")
    for (var i = 1; i < lines.length; i++) {
      var line = lines[i].replace(/\s+/g, " ").trim()
      if (line === "") continue
      var parts = line.split(" ")
      if (parts.length >= 6 && parts[parts.length - 1] === "/") {
        var capacity = parseInt(String(parts[parts.length - 2]).replace("%", ""), 10)
        return isNaN(capacity) ? 0 : clampPercent(capacity)
      }
    }
    for (var j = 1; j < lines.length; j++) {
      var tokens = lines[j].split(/\s+/)
      for (var k = 0; k < tokens.length; k++) {
        if (tokens[k].indexOf("%") !== -1) {
          var percent = parseInt(tokens[k].replace("%", ""), 10)
          if (!isNaN(percent)) return clampPercent(percent)
        }
      }
    }
    return 0
  } catch (error) {
    return 0
  }
}

if (typeof module !== "undefined" && module.exports) {
  module.exports = {
    clampPercent: clampPercent,
    parseStatLine: parseStatLine,
    cpuPercent: cpuPercent,
    parseMemInfo: parseMemInfo,
    parseDiskInfo: parseDiskInfo
  }
}
