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
        #expect(Format.statusTitle(next: meeting, now: now, strings: en, timeZone: utc) == "📅 Standup · in 12 min · 📍 Room 3")
        #expect(Format.statusTitle(next: meeting, now: now, strings: cs, timeZone: utc) == "📅 Standup · za 12 min · 📍 Room 3")
    }

    @Test func statusTitleLaterShowsClock() {
        let meeting = m(startIn: 2 * 3600)
        #expect(Format.statusTitle(next: meeting, now: now, strings: en, timeZone: utc) == "📅 Standup · at 10:00")
        #expect(Format.statusTitle(next: meeting, now: now, strings: cs, timeZone: utc) == "📅 Standup · v 10:00")
    }

    @Test func statusTitleTruncatesLongName() {
        let meeting = m(String(repeating: "x", count: 40), startIn: 600)
        #expect(Format.statusTitle(next: meeting, now: now, strings: en).contains(String(repeating: "x", count: 23) + "…"))
    }

    @Test func menuLine() {
        let meeting = m(startIn: 3600, location: "Room 3", notes: "https://zoom.us/j/1")
        #expect(Format.menuLine(meeting, now: now, isPast: false, strings: en, timeZone: utc) == "9:00   Standup   📍 Room 3  🎥")
        let running = m(startIn: -60)
        #expect(Format.menuLine(running, now: now, isPast: false, strings: en, timeZone: utc) == "▶︎ 7:59   Standup")
        #expect(!Format.menuLine(running, now: now, isPast: true, strings: en, timeZone: utc).hasPrefix("▶︎"))
    }

    @Test func menuLineUntitled() {
        #expect(Format.menuLine(m("", startIn: 3600), now: now, isPast: false, strings: cs, timeZone: utc) == "9:00   (bez názvu)")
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
