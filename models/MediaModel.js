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
    canPrevious: canPrevious,
    canNext: canNext,
    canToggle: canToggle
  }
}
