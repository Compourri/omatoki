// Pure media selection helpers. QML imports the functions directly; Node
// tests require() the same file through the guarded export block.
//
// Players are MPRIS objects: the only fields read here are trackTitle,
// trackArtist and isPlaying, so tests can pass plain objects.

function hasMetadata(player) {
  if (!player) return false
  var title = String(player.trackTitle === undefined || player.trackTitle === null ? "" : player.trackTitle)
  var artist = String(player.trackArtist === undefined || player.trackArtist === null ? "" : player.trackArtist)
  return title.replace(/^\s+|\s+$/g, "") !== "" || artist.replace(/^\s+|\s+$/g, "") !== ""
}

function isPlaying(player) {
  return !!(player && player.isPlaying)
}

// Preference order: a playing player with metadata, then a paused player with
// metadata, then any player with metadata, then the first player of any kind.
function selectPlayer(players) {
  var list = players || []
  var count = list.length || 0
  var i

  for (i = 0; i < count; i++) {
    if (isPlaying(list[i]) && hasMetadata(list[i])) return list[i]
  }
  for (i = 0; i < count; i++) {
    if (!isPlaying(list[i]) && hasMetadata(list[i])) return list[i]
  }
  for (i = 0; i < count; i++) {
    if (hasMetadata(list[i])) return list[i]
  }
  return count > 0 ? list[0] : null
}

function trackTitle(player) {
  if (!player) return ""
  return String(player.trackTitle === undefined || player.trackTitle === null ? "" : player.trackTitle)
}

function trackArtist(player) {
  if (!player) return ""
  return String(player.trackArtist === undefined || player.trackArtist === null ? "" : player.trackArtist)
}

function trackArtUrl(player) {
  if (!player) return ""
  return String(player.trackArtUrl === undefined || player.trackArtUrl === null ? "" : player.trackArtUrl)
}

// Artwork is loaded by the host shell, so the player only gets to choose
// between two narrow destinations: a public HTTPS URL, or an absolute local
// path that the loader checks against allowed roots. Anything else gets a
// placeholder instead of being handed to an Image element.
function isPrivateHost(host) {
  var value = String(host || "").toLowerCase()
  return value === "localhost" || value === "::1" || value === "[::1]"
    || /^127(?:\.|$)/.test(value)
    || /^10\./.test(value)
    || /^192\.168\./.test(value)
    || /^169\.254\./.test(value)
    || /^172\.(1[6-9]|2\d|3[01])\./.test(value)
    || /^100\.64\./.test(value)
    || /^\[?::ffff:/i.test(value)
    || /^\[?(?:fc00|fd|fe80):/i.test(value)
}

function artworkRequest(rawUrl, roots) {
  var unsupported = { mode: "", value: "" }
  var url = String(rawUrl === undefined || rawUrl === null ? "" : rawUrl)
    .replace(/^\s+|\s+$/g, "")

  if (url.length === 0 || url.length > 2048 || /[\u0000-\u001f\u007f]/.test(url)) return unsupported

  var remote = /^https:\/\/([^\/?#]+)([^\s]*)$/i.exec(url)
  if (remote) {
    var authority = remote[1]
    if (authority.indexOf("@") !== -1) return unsupported

    var host = authority
    if (host.indexOf(":") !== -1) {
      var split = host.lastIndexOf(":")
      var port = host.slice(split + 1)
      if (!/^\d+$/.test(port) || port !== "443") return unsupported
      host = host.slice(0, split)
    }
    if (!/^[A-Za-z0-9.-]+$/.test(host) || /^\.|\.$|\.\./.test(host)) return unsupported
    if (/^[0-9.]+$/.test(host) || isPrivateHost(host)) return unsupported
    return { mode: "https", value: url }
  }

  if (!/^file:\/\//i.test(url)) return unsupported
  var rawPath = url.slice(7)
  if (/^localhost\//i.test(rawPath)) rawPath = rawPath.slice(9)
  if (rawPath.charAt(0) !== "/") return unsupported

  var path
  try {
    path = decodeURIComponent(rawPath)
  } catch (error) {
    return unsupported
  }
  if (path.charAt(0) !== "/" || /[\u0000-\u001f\u007f]/.test(path)) return unsupported
  if (/(^|\/)\.\.(\/|$)/.test(path)) return unsupported

  var allowed = roots || []
  if (allowed.length > 0) {
    var inside = false
    for (var i = 0; i < allowed.length; i++) {
      var root = String(allowed[i] || "").replace(/\/+$/, "")
      if (root !== "" && (path === root || path.indexOf(root + "/") === 0)) {
        inside = true
        break
      }
    }
    if (!inside) return unsupported
  }
  return { mode: "file", value: path }
}

function canPrevious(player) {
  return !!(player && player.canGoPrevious)
}

function canNext(player) {
  return !!(player && player.canGoNext)
}

function canToggle(player) {
  return !!(player && (player.canTogglePlaying || player.canPlay || player.canPause))
}

if (typeof module !== "undefined" && module.exports) {
  module.exports = {
    hasMetadata: hasMetadata,
    isPlaying: isPlaying,
    selectPlayer: selectPlayer,
    trackTitle: trackTitle,
    trackArtist: trackArtist,
    trackArtUrl: trackArtUrl,
    artworkRequest: artworkRequest,
    isPrivateHost: isPrivateHost,
    canPrevious: canPrevious,
    canNext: canNext,
    canToggle: canToggle
  }
}
