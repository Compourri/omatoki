const test = require("node:test")
const assert = require("node:assert/strict")
const Calendar = require("../models/CalendarModel.js")

test("month grid is always six weeks of seven days", () => {
  for (let year = 2024; year <= 2028; year++) {
    for (let month = 0; month < 12; month++) {
      for (const weekStart of [0, 1]) {
        const weeks = Calendar.monthGrid(year, month, weekStart, "2026-11-27")
        assert.equal(weeks.length, 6)
        let inMonth = 0
        let todayCount = 0
        let previousKey = null
        for (const week of weeks) {
          assert.equal(week.days.length, 7)
          assert.ok(week.week >= 1 && week.week <= 53)
          for (const day of week.days) {
            if (day.inMonth) inMonth++
            if (day.today) todayCount++
            if (previousKey !== null) {
              const previous = new Date(previousKey + "T12:00:00Z")
              previous.setUTCDate(previous.getUTCDate() + 1)
              assert.equal(day.key, previous.toISOString().slice(0, 10))
            }
            previousKey = day.key
          }
        }
        assert.equal(inMonth, new Date(Date.UTC(year, month + 1, 0)).getUTCDate())
        assert.equal(todayCount, year === 2026 && month === 10 ? 1 : 0)
      }
    }
  }
})

test("month grid starts on the configured weekday", () => {
  for (const weekStart of [0, 1]) {
    const weeks = Calendar.monthGrid(2026, 8, weekStart, "")
    assert.equal(weeks[0].days[0].weekday, weekStart)
    assert.equal(weeks[5].days[6].weekday, (weekStart + 6) % 7)
  }
})

test("ISO week numbers handle year boundaries", () => {
  assert.equal(Calendar.isoWeek(2020, 11, 31), 53)
  assert.equal(Calendar.isoWeek(2021, 0, 4), 1)
  assert.equal(Calendar.isoWeek(2026, 0, 1), 1)
  assert.equal(Calendar.isoWeek(2026, 11, 31), 53)
})

test("year progress runs from zero to one", () => {
  assert.equal(Calendar.yearProgress(2026, 0, 1), 0)
  assert.equal(Calendar.yearProgressPercent(2026, 0, 1), 0)
  assert.equal(Calendar.yearProgress(2026, 11, 31), 364 / 365)
  assert.equal(Calendar.yearProgressPercent(2026, 11, 31), 100)
  assert.equal(Calendar.yearProgressPercent(2024, 11, 31), 100)
})

test("life progress is clamped and validated", () => {
  assert.equal(Calendar.parseBirthYear("1995", 2026), 1995)
  assert.equal(Calendar.parseBirthYear("2030", 2026), 0)
  assert.equal(Calendar.parseBirthYear("1800", 2026), 0)
  assert.equal(Calendar.parseLifeExpectancy("0"), 90)
  assert.equal(Calendar.parseLifeExpectancy("200"), 90)
  assert.equal(Calendar.lifeProgress(31, 90), 31 / 90)
  assert.equal(Calendar.lifeProgressPercent(90, 90), 100)
  assert.equal(Calendar.lifeProgress(0, 90), 0)
})

test("month stepping crosses year boundaries", () => {
  assert.deepEqual(Calendar.stepMonth(2026, 11, 1), { year: 2027, month: 0 })
  assert.deepEqual(Calendar.stepMonth(2026, 0, -1), { year: 2025, month: 11 })
  assert.deepEqual(Calendar.stepMonth(2026, 5, 12), { year: 2027, month: 5 })
})

test("week start normalizes locale values", () => {
  assert.equal(Calendar.normalizedWeekStart("monday", 0), 1)
  assert.equal(Calendar.normalizedWeekStart("sunday", 1), 0)
  assert.equal(Calendar.normalizedWeekStart(null, 6), 6)
  assert.equal(Calendar.normalizedWeekStart("", 9), 2)
  assert.deepEqual(Calendar.weekdayOrder(1), [1, 2, 3, 4, 5, 6, 0])
})

test("clock format ring is stable and cycles", () => {
  const ring = Calendar.clockFormatRing("h:mm AP", "ddd d MMM", Calendar.clockFormats(false))
  assert.equal(ring[0], "dddd HH:mm")
  // The configured format is already a preset, so only the alternate is
  // appended; the ring must not contain duplicates.
  assert.equal(ring[ring.length - 1], "ddd d MMM")
  assert.equal(ring.length, 9)
  assert.equal(Calendar.nextClockFormat(ring, "h:mm AP"), "ddd d MMM HH:mm")
  assert.equal(Calendar.nextClockFormat(ring, "ddd d MMM"), "dddd HH:mm")
  assert.equal(Calendar.nextClockFormat(ring, "not-in-ring"), "dddd HH:mm")
})

test("clock formats follow 12/24-hour and seconds tokens", () => {
  assert.equal(Calendar.timeFormatForBar("dddd HH:mm"), "HH:mm")
  assert.equal(Calendar.timeFormatForBar("h:mm AP"), "h:mm AP")
  assert.equal(Calendar.timeFormatForBar("HH:mm:ss"), "HH:mm:ss")
  assert.equal(Calendar.timeFormatForBar("h:mm:ss AP"), "h:mm:ss AP")
  assert.equal(Calendar.timeFormatForBar("yyyy-MM-dd HH:mm"), "HH:mm")
  assert.equal(Calendar.clockNeedsSeconds("dddd HH:mm:ss"), true)
  assert.equal(Calendar.clockNeedsSeconds("ddd d MMM"), false)
  assert.equal(Calendar.clockNeedsSeconds("'seconds' HH:mm"), false)
})

test("next tick is always inside one step", () => {
  assert.equal(Calendar.msUntilNextTick(1000, 60000), 59000)
  assert.equal(Calendar.msUntilNextTick(60000, 60000), 60000)
  assert.equal(Calendar.msUntilNextTick(59999, 60000), 1)
  assert.equal(Calendar.msUntilNextTick(0, 1000), 1000)
})
