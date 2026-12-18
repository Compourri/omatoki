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

const artworkRoots = ["/tmp", "/home/george/Music"]
function artworkRequest(value) {
  return Media.artworkRequest(value, artworkRoots)
}

test("artwork requests accept only public HTTPS and allowed local paths", () => {
  assert.deepEqual(artworkRequest("https://images.example.com/cover.jpg"), {
    mode: "https",
    value: "https://images.example.com/cover.jpg"
  })
  assert.deepEqual(artworkRequest("https://images.example.com:443/cover.jpg"), {
    mode: "https",
    value: "https://images.example.com:443/cover.jpg"
  })
  assert.deepEqual(artworkRequest("file:///home/george/Music/a.png"), {
    mode: "file",
    value: "/home/george/Music/a.png"
  })
  assert.deepEqual(artworkRequest("file://localhost/tmp/a.png"), {
    mode: "file",
    value: "/tmp/a.png"
  })
  assert.deepEqual(artworkRequest("file:///home/george/Music/a%20b.png"), {
    mode: "file",
    value: "/home/george/Music/a b.png"
  })
})

test("artwork requests reject unsafe destinations and malformed values", () => {
  const rejected = [
    "",
    "http://images.example.com/a.png",
    "file:///etc/passwd",
    "file:///home/george/../secret.png",
    "file:///tmp/%ZZ",
    "data:image/png;base64,AAAA",
    "image://provider/cover",
    "https://127.0.0.1/a.png",
    "https://localhost/a.png",
    "https://192.168.1.4/a.png",
    "https://[::1]/a.png",
    "https://[::ffff:127.0.0.1]/a.png",
    "https://images.example.com:8443/a.png",
    "https://1.2.3.4/a.png",
    "https://example.com./a.png",
    "https://user@example.com/a.png",
    "https://user:pass@10.0.0.5/a.png",
    "https://example.com/a\u0000.png",
    "x".repeat(2049)
  ]
  rejected.forEach(value => {
    assert.deepEqual(artworkRequest(value), { mode: "", value: "" })
  })
})
