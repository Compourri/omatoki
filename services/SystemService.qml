import QtQuick
import Quickshell
import Quickshell.Io
import "../models/SystemModel.js" as SystemModel

// System monitor service.
//
// Quickshell has no native CPU/memory/disk provider in this build, so one
// shell process reads the three cheap sources at once. Polling runs only
// while the panel is open.
Item {
  id: root

  visible: false
  width: 0
  height: 0

  property bool active: false
  property int intervalMs: 2000
  property int cpu: 0
  property int ram: 0
  property int disk: 0

  property var previousStat: null

  onActiveChanged: {
    if (active) {
      pollNow()
      pollTimer.start()
    } else {
      pollTimer.stop()
      pollProc.running = false
      previousStat = null
      cpu = 0
      ram = 0
      disk = 0
    }
  }

  function pollNow() {
    if (!active || pollProc.running) return
    pollProc.running = true
  }

  function consume(raw) {
    var text = String(raw || "")
    var memAt = text.indexOf("--MEM--")
    var dfAt = text.indexOf("--DF--")

    var statText = memAt >= 0 ? text.slice(0, memAt) : text
    var memText = memAt >= 0 && dfAt > memAt ? text.slice(memAt + 7, dfAt) : ""
    var dfText = dfAt >= 0 ? text.slice(dfAt + 6) : ""

    var stat = SystemModel.parseStatLine(statText.split("\n")[0])
    if (stat) {
      if (previousStat) cpu = SystemModel.cpuPercent(previousStat, stat)
      previousStat = stat
    }

    ram = SystemModel.parseMemInfo(memText)
    disk = SystemModel.parseDiskInfo(dfText)
  }

  Timer {
    id: pollTimer
    interval: Math.max(500, root.intervalMs)
    repeat: true
    onTriggered: root.pollNow()
  }

  Process {
    id: pollProc
    command: ["sh", "-c", "cat /proc/stat; echo '--MEM--'; cat /proc/meminfo; echo '--DF--'; df -P /"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.consume(text)
    }
  }
}
