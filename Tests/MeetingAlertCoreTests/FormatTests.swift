import Foundation
import Testing
@testable import MeetingAlertCore

@Suite struct FormatTests {
    let utc = TimeZone(identifier: "UTC")!
    // 2027-01-15 08:00:00 UTC
    let now = Date(timeIntervalSince1970: 1_800_000_000)
    let en = Strings(.en)
    let cs = Strings(.cs)

    func m(_ title: String = "Standup", startIn: TimeInterval, location: String? = nil, notes: String? = nil) -> Meeting {
        Meeting(id: title, title: title, start: now.addingTimeInterval(startIn), end: now.addingTimeInterval(startIn + 1800),
                location: location, notes: notes)
    }

    @Test func truncate() {
        #expect(Format.truncate("short", max: 10) == "short")
        #expect(Format.truncate("exactly10!", max: 10) == "exactly10!")
        #expect(Format.truncate("this is too long", max: 8) == "this is…")
        #expect(Format.truncate("this is too long", max: 8).count == 8)
    }

    @Test func time() {
        #expect(Format.time(now, timeZone: utc) == "8:00")
        #expect(Format.time(now.addingTimeInterval(5 * 3600 + 5 * 60), timeZone: utc) == "13:05")
    }

    @Test func countdown() {
        #expect(Format.countdown(secondsUntilStart: 60).text == "1:00")
        #expect(Format.countdown(secondsUntilStart: 59.2).text == "1:00")
        #expect(Format.countdown(secondsUntilStart: 42).text == "0:42")
        #expect(!Format.countdown(secondsUntilStart: 1).started)
        let after = Format.countdown(secondsUntilStart: -75.6)
        #expect(after.text == "1:15")
        #expect(after.started)
        #expect(Format.countdown(secondsUntilStart: 0).started)
    }

    @Test func whereTextPrefersRoom() {
        let meeting = m(startIn: 600, location: "Zasedačka Vltava", notes: "https://meet.google.com/abc-defg-hij")
        #expect(Format.whereText(meeting) == "📍 Zasedačka Vltava")
    }

    @Test func whereTextUnknownLinkShowsDomain() {
        let meeting = Meeting(id: "x", title: "X", start: now, end: now, url: URL(string: "https://calls.example.com/r/1"))
        #expect(Format.whereText(meeting) == "🔗 calls.example.com")
        #expect(Format.menuLine(meeting, now: now.addingTimeInterval(-60), isPast: false, strings: en, timeZone: utc)
                    .hasSuffix("  🔗"))
    }

    @Test func whereTextOnlineOnly() {
        #expect(Format.whereText(m(startIn: 600, location: "https://meet.google.com/abc-defg-hij")) == "🎥 Google Meet")
        #expect(Format.whereText(m(startIn: 600)) == nil)
    }

    @Test func whereTextTruncatesLongRoom() {
        let long = String(repeating: "R", count: 50)
        #expect(Format.whereText(m(startIn: 600, location: long))?.count == "📍 ".count + 30)
    }

    @Test func statusTitleNoMeeting() {
        #expect(Format.statusTitle(next: nil, now: now, strings: en) == "📅")
    }

    @Test func statusTitleSoonWithRoom() {
        let meeting = m(startIn: 11 * 60 + 30, location: "Room 3")
        #expect(Format.statusTitle(next: meeting, now: now, strings: en, timeZone: utc) == "📅 Standup · in 12 min · for 30 min · 📍 Room 3")
        #expect(Format.statusTitle(next: meeting, now: now, strings: cs, timeZone: utc) == "📅 Standup · za 12 min · na 30 min · 📍 Room 3")
    }

    @Test func statusTitleLaterShowsClock() {
        let meeting = m(startIn: 2 * 3600)
        #expect(Format.statusTitle(next: meeting, now: now, strings: en, timeZone: utc) == "📅 Standup · at 10:00 · for 30 min")
        #expect(Format.statusTitle(next: meeting, now: now, strings: cs, timeZone: utc) == "📅 Standup · v 10:00 · na 30 min")
    }

    @Test func statusTitleTruncatesLongName() {
        let meeting = m(String(repeating: "x", count: 40), startIn: 600)
        #expect(Format.statusTitle(next: meeting, now: now, strings: en).contains(String(repeating: "x", count: 23) + "…"))
    }

    @Test func menuLine() {
        let meeting = m(startIn: 3600, location: "Room 3", notes: "https://zoom.us/j/1")
        #expect(Format.menuLine(meeting, now: now, isPast: false, strings: en, timeZone: utc) == "9:00   Standup · 30 min   📍 Room 3  🎥")
        let running = m(startIn: -60)
        #expect(Format.menuLine(running, now: now, isPast: false, strings: en, timeZone: utc) == "▶︎ 7:59   Standup")
        #expect(Format.menuDetail(running, now: now, isPast: false, strings: en, timeZone: utc) == "29 min left · ends at 8:29")
        #expect(Format.menuDetail(running, now: now, isPast: false, strings: cs, timeZone: utc) == "zbývá 29 min · končí v 8:29")
        #expect(Format.menuDetail(running, now: now, isPast: true, strings: en, timeZone: utc) == nil)
        #expect(Format.menuDetail(meeting, now: now, isPast: false, strings: en, timeZone: utc) == nil)
        #expect(!Format.menuLine(running, now: now, isPast: true, strings: en, timeZone: utc).hasPrefix("▶︎"))
    }

    @Test func menuLineUntitled() {
        #expect(Format.menuLine(m("", startIn: 3600), now: now, isPast: false, strings: cs, timeZone: utc) == "9:00   (bez názvu) · 30 min")
    }

    @Test func duration() {
        #expect(Format.duration(minutes: 5) == "5 min")
        #expect(Format.duration(minutes: 59) == "59 min")
        #expect(Format.duration(minutes: 60) == "1 h")
        #expect(Format.duration(minutes: 90) == "1 h 30 min")
        #expect(Format.duration(minutes: 125) == "2 h 5 min")
        #expect(Format.duration(minutes: -3) == "0 min")
    }

    @Test func lengthRoundsToMinutes() {
        let short = Meeting(id: "a", title: "A", start: now, end: now.addingTimeInterval(5 * 60))
        let long = Meeting(id: "b", title: "B", start: now, end: now.addingTimeInterval(3600 + 29))
        #expect(Format.length(short) == "5 min")
        #expect(Format.length(long) == "1 h")
    }

    @Test func leftRoundsUpToWholeMinutes() {
        #expect(Format.left(until: now.addingTimeInterval(12 * 60), now: now) == "12 min")
        #expect(Format.left(until: now.addingTimeInterval(11 * 60 + 1), now: now) == "12 min")
        #expect(Format.left(until: now.addingTimeInterval(1), now: now) == "1 min")
        #expect(Format.left(until: now.addingTimeInterval(80 * 60), now: now) == "1 h 20 min")
    }

    @Test func runningTitle() {
        let running = m(startIn: -18 * 60, location: "Room 3")
        #expect(Format.runningTitle(running, now: now, strings: en) == "▶︎ Standup · 12 min left")
        #expect(Format.runningTitle(running, now: now, strings: cs) == "▶︎ Standup · zbývá 12 min")
    }

    @Test func runningTitleShowsPlaceOnlyFirstFiveMinutes() {
        let justStarted = m(startIn: -4 * 60, location: "Room 3")
        #expect(Format.runningTitle(justStarted, now: now, strings: en) == "▶︎ Standup · 26 min left · 📍 Room 3")
        let online = m(startIn: -60, location: "https://meet.google.com/abc-defg-hij")
        #expect(Format.runningTitle(online, now: now, strings: cs) == "▶︎ Standup · zbývá 29 min · 🎥 Google Meet")
        #expect(Format.runningTitle(m(startIn: -5 * 60, location: "Room 3"), now: now, strings: en)
                    == "▶︎ Standup · 25 min left")
    }

    @Test func menuBarTitlePrefersRunningMeeting() {
        let running = m("Standup", startIn: -18 * 60)
        let next = m("Retro", startIn: 40 * 60)
        #expect(Format.menuBarTitle(current: nil, next: nil, now: now, strings: en) == "📅")
        #expect(Format.menuBarTitle(current: running, next: next, now: now, strings: cs, timeZone: utc)
                    == "▶︎ Standup · zbývá 12 min")
        #expect(Format.menuBarTitle(current: nil, next: next, now: now, strings: en, timeZone: utc)
                    == "📅 Retro · in 40 min · for 30 min")
    }

    @Test func endReminder() {
        let running = m("Standup", startIn: -25 * 60)
        let soon = m("Retro", startIn: 10 * 60, location: "Room 3")
        let r = Format.endReminder(running, next: soon, now: now, strings: cs, timeZone: utc)
        #expect(r.headline == "Končí za 5 min")
        #expect(r.title == "Standup")
        #expect(r.next == "Další: Retro · za 10 min · 📍 Room 3")
        // A next meeting more than an hour away is not worth mentioning.
        let far = m("Retro", startIn: 2 * 3600)
        #expect(Format.endReminder(running, next: far, now: now, strings: en, timeZone: utc).next == nil)
        #expect(Format.endReminder(running, next: nil, now: now, strings: en).headline == "Ends in 5 min")
        let ending = m("Standup", startIn: -30 * 60)
        #expect(Format.endReminder(ending, next: nil, now: now, strings: cs).headline == "Právě končí")
        #expect(Format.endReminder(ending, next: nil, now: now.addingTimeInterval(20), strings: en).headline == "Ending now")
    }

    @Test func dayHeader() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = utc
        #expect(Format.dayHeader(now.addingTimeInterval(3600), now: now, strings: en, calendar: cal) == "Today")
        #expect(Format.dayHeader(now.addingTimeInterval(86400), now: now, strings: cs, calendar: cal) == "Zítra")
        #expect(Format.dayHeader(now.addingTimeInterval(-86400), now: now, strings: cs, calendar: cal) == "Včera")
        #expect(Format.dayHeader(now.addingTimeInterval(3 * 86400), now: now, strings: en, calendar: cal) == "Later")
    }
}
