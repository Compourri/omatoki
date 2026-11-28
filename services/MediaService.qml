import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import "../models/MediaModel.js" as MediaModel

// MPRIS media service.
//
// Reads the live player list from Quickshell and exposes the one player worth
// showing, plus transport actions. No polling: Mpris.players is reactive, and
// the selection is recomputed whenever the list or a player's state changes.
Item {
  id: root

  visible: false
  width: 0
  height: 0

  readonly property var players: Mpris.players ? Mpris.players.values : []
  readonly property var player: MediaModel.selectPlayer(players)

  readonly property bool available: player !== null
  readonly property bool hasTrack: MediaModel.hasMetadata(player)
  readonly property string title: MediaModel.trackTitle(player)
  readonly property string artist: MediaModel.trackArtist(player)
  readonly property string artUrl: MediaModel.trackArtUrl(player)
  readonly property bool playing: MediaModel.isPlaying(player)
  readonly property bool canPrevious: MediaModel.canPrevious(player)
  readonly property bool canNext: MediaModel.canNext(player)
  readonly property bool canToggle: MediaModel.canToggle(player)
  readonly property string identity: player ? String(player.identity || "") : ""

  function previous() {
    if (player && player.canGoPrevious) player.previous()
  }

  function next() {
    if (player && player.canGoNext) player.next()
  }

  function toggle() {
    if (!player) return
    if (player.canTogglePlaying) player.togglePlaying()
    else if (playing && player.canPause) player.pause()
    else if (!playing && player.canPlay) player.play()
  }
}
