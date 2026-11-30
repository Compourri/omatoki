const test = require("node:test")
const assert = require("node:assert/strict")
const System = require("../models/SystemModel.js")
const fs = require("node:fs")
const path = require("node:path")

function fixture(name) {
  return fs.readFileSync(path.join(__dirname, "fixtures", name), "utf8")
}

test("CPU samples parse and delta correctly", () => {
  const first = System.parseStatLine("cpu  100 0 50 850 0 0 0 0 0 0")
  const second = System.parseStatLine("cpu  150 0 75 925 0 0 0 0 0 0")
  assert.deepEqual(first, { idle: 850, total: 1000 })
  assert.deepEqual(second, { idle: 925, total: 1150 })
  assert.equal(System.cpuPercent(first, second), 50)
  assert.equal(System.cpuPercent(second, first), 0)
  assert.equal(System.cpuPercent(null, second), 0)
})

test("memory usage uses MemAvailable", () => {
  assert.equal(System.parseMemInfo(fixture("meminfo.txt")), 25)
  assert.equal(System.parseMemInfo(""), 0)
  assert.equal(System.parseMemInfo("garbage"), 0)
})

test("disk parsing handles the root mount and percentage fallback", () => {
  assert.equal(System.parseDiskInfo(fixture("df.txt")), 63)
  assert.equal(System.parseDiskInfo("Filesystem 1K-blocks Used Available Capacity Mounted on\n/dev/sda1 100 40 60 40% /"), 40)
  assert.equal(System.parseDiskInfo(""), 0)
})

test("percentages are clamped", () => {
  assert.equal(System.clampPercent(-5), 0)
  assert.equal(System.clampPercent(105), 100)
  assert.equal(System.clampPercent("42.6"), 43)
  assert.equal(System.clampPercent("nope"), 0)
})
