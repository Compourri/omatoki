const test = require("node:test")
const assert = require("node:assert/strict")
const Clock = require("../models/ClockModel.js")

test("format ring keeps presets, alt and current without duplicates", () => {
  const ring = Clock.clockFormatRing("dddd HH:mm", "d MMMM yyyy", ["HH:mm", "dddd HH:mm"])
  assert.deepEqual(ring, ["HH:mm", "dddd HH:mm", "d MMMM yyyy"])
})

test("format ring always has a usable entry", () => {
  assert.deepEqual(Clock.clockFormatRing("", "", []), ["HH:mm"])
  assert.deepEqual(Clock.clockFormatRing("HH:mm", "", []), ["HH:mm"])
})

test("next format cycles and wraps", () => {
  const ring = ["a", "b", "c"]
  assert.equal(Clock.nextClockFormat(ring, "a"), "b")
  assert.equal(Clock.nextClockFormat(ring, "c"), "a")
  assert.equal(Clock.nextClockFormat(ring, "missing"), "a")
  assert.equal(Clock.nextClockFormat([], "a"), "")
})

test("ISO week literals are zero padded", () => {
  assert.equal(Clock.isoWeekLiteral(2026, 0, 1), "01")
  assert.equal(Clock.isoWeek(2026, 10, 28), 48)
  assert.equal(Clock.pad2(4), "04")
})
