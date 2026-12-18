import QtQuick
import Quickshell
import Quickshell.Io
import "../models/MediaModel.js" as MediaModel

// Bounded artwork loader.
//
// The player only chooses between a public HTTPS URL and a local path under
// one of the allowed roots. The helper script enforces the byte cap while
// streaming into a cache file; the Image element caps decoded pixels.
Item {
  id: root

  visible: false
  width: 0
  height: 0

  property string sourceUrl: ""
  property int maxBytes: 1048576
  property int timeoutSeconds: 5

  property string currentPath: ""

  readonly property var allowedRoots: buildRoots()
  readonly property var request: MediaModel.artworkRequest(sourceUrl, allowedRoots)
  readonly property string destinationPath: cacheDir() + "/artwork.bin"
  readonly property string localUrl: currentPath !== "" ? toFileUrl(currentPath) : ""

  readonly property string scriptPath: localPath(Qt.resolvedUrl("../scripts/load-artwork.sh"))

  function localPath(url) {
    var value = String(url)
    if (value.indexOf("file://") === 0) value = value.slice(7)
    return decodeURIComponent(value)
  }

  function toFileUrl(path) {
    return "file://" + encodeURI(path).replace(/#/g, "%23").replace(/\?/g, "%3F")
  }

  function buildRoots() {
    var home = Quickshell.env("HOME") || ""
    var cache = Quickshell.env("XDG_CACHE_HOME") || (home !== "" ? home + "/.cache" : "")
    var data = Quickshell.env("XDG_DATA_HOME") || (home !== "" ? home + "/.local/share" : "")
    var music = Quickshell.env("XDG_MUSIC_HOME") || (home !== "" ? home + "/Music" : "")
    var pictures = Quickshell.env("XDG_PICTURES_HOME") || (home !== "" ? home + "/Pictures" : "")
    var runtime = Quickshell.env("XDG_RUNTIME_DIR") || ""
    return [cache, data, music, pictures, runtime, "/tmp"].filter(function(path) {
      return path !== ""
    })
  }

  function cacheDir() {
    var cache = Quickshell.env("XDG_CACHE_HOME")
      || (Quickshell.env("HOME") || "") + "/.cache"
    return cache + "/omatoki"
  }

  function start() {
    currentPath = ""
    loaderProc.running = false

    var mode = root.request && root.request.mode ? root.request.mode : ""
    if (mode === "") return

    loaderProc.command = ["bash", scriptPath, mode, root.request.value, destinationPath,
      String(maxBytes), String(timeoutSeconds)].concat(allowedRoots)
    Qt.callLater(function() { loaderProc.running = true })
  }

  onRequestChanged: function() { root.start() }

  Process {
    id: loaderProc
    onExited: function(code) {
      if (code === 0) root.currentPath = root.destinationPath
    }
  }
}
