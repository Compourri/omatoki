const test = require("node:test")
const assert = require("node:assert/strict")
const Media = require("../models/MediaModel.js")

function player(fields) {
  return Object.assign({ trackTitle: "", trackArtist: "", isPlaying: false }, fields)
}

test("metadata means a title or an artist", () => {
  assert.equal(Media.hasMetadata(player({ trackTitle: "Song" })), true)
  assert.equal(Media.hasMetadata(player({ trackArtist: "Band" })), true)
  assert.equal(Media.hasMetadata(player({ trackTitle: "   " })), false)
  assert.equal(Media.hasMetadata(null), false)
})

test("selection prefers a playing player with metadata", () => {
  const paused = player({ trackTitle: "Paused", isPlaying: false })
  const playing = player({ trackTitle: "Playing", isPlaying: true })
  const empty = player({ isPlaying: true })
  assert.equal(Media.selectPlayer([paused, empty, playing]), playing)
})

test("selection falls back to paused, then any metadata, then the first player", () => {
  const paused = player({ trackTitle: "Paused", isPlaying: false })
  const metadataOnly = player({ trackArtist: "Quiet", isPlaying: false })
  const empty = player({ isPlaying: true })
  assert.equal(Media.selectPlayer([empty, metadataOnly]), metadataOnly)
  assert.equal(Media.selectPlayer([empty, paused]), paused)
  assert.equal(Media.selectPlayer([empty]), empty)
  assert.equal(Media.selectPlayer([]), null)
  assert.equal(Media.selectPlayer(null), null)
})

test("track fields tolerate missing players and properties", () => {
  assert.equal(Media.trackTitle(null), "")
  assert.equal(Media.trackArtist(undefined), "")
  assert.equal(Media.trackArtUrl(player({ trackArtUrl: "file:///art.png" })), "file:///art.png")
  assert.equal(Media.canPrevious(player({ canGoPrevious: true })), true)
  assert.equal(Media.canNext(player({ canGoNext: false })), false)
  assert.equal(Media.canToggle(player({ canTogglePlaying: true })), true)
  assert.equal(Media.canToggle(player({ canPlay: true })), true)
  assert.equal(Media.canToggle(player({})), false)
})
