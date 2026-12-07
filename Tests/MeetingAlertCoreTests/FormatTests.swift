import XCTest
@testable import MeetingAlertCore

final class FormatTests: XCTestCase {
    let utc = TimeZone(identifier: "UTC")!
    // 2027-01-15 08:00:00 UTC
    let now = Date(timeIntervalSince1970: 1_800_000_000)
    let en = Strings(.en)
    let cs = Strings(.cs)

    func m(_ title: String = "Standup", startIn: TimeInterval, location: String? = nil, notes: String? = nil) -> Meeting {
        Meeting(id: title, title: title, start: now.addingTimeInterval(startIn), end: now.addingTimeInterval(startIn + 1800),
                location: location, notes: notes)
    }

    func testTruncate() {
        XCTAssertEqual(Format.truncate("short", max: 10), "short")
        XCTAssertEqual(Format.truncate("exactly10!", max: 10), "exactly10!")
        XCTAssertEqual(Format.truncate("this is too long", max: 8), "this is…")
        XCTAssertEqual(Format.truncate("this is too long", max: 8).count, 8)
    }

    func testTime() {
        XCTAssertEqual(Format.time(now, timeZone: utc), "8:00")
        XCTAssertEqual(Format.time(now.addingTimeInterval(5 * 3600 + 5 * 60), timeZone: utc), "13:05")
    }

    func testCountdown() {
        XCTAssertEqual(Format.countdown(secondsUntilStart: 60).text, "1:00")
        XCTAssertEqual(Format.countdown(secondsUntilStart: 59.2).text, "1:00")
        XCTAssertEqual(Format.countdown(secondsUntilStart: 42).text, "0:42")
        XCTAssertFalse(Format.countdown(secondsUntilStart: 1).started)
        let after = Format.countdown(secondsUntilStart: -75.6)
        XCTAssertEqual(after.text, "1:15")
        XCTAssertTrue(after.started)
        XCTAssertTrue(Format.countdown(secondsUntilStart: 0).started)
    }

    func testWhereTextPrefersRoom() {
        let meeting = m(startIn: 600, location: "Zasedačka Vltava", notes: "https://meet.google.com/abc-defg-hij")
        XCTAssertEqual(Format.whereText(meeting), "📍 Zasedačka Vltava")
    }

    func testWhereTextOnlineOnly() {
        XCTAssertEqual(Format.whereText(m(startIn: 600, location: "https://meet.google.com/abc-defg-hij")), "🎥 Google Meet")
        XCTAssertNil(Format.whereText(m(startIn: 600)))
    }

    func testWhereTextTruncatesLongRoom() {
        let long = String(repeating: "R", count: 50)
        XCTAssertEqual(Format.whereText(m(startIn: 600, location: long))?.count, "📍 ".count + 30)
    }

    func testStatusTitleNoMeeting() {
        XCTAssertEqual(Format.statusTitle(next: nil, now: now, strings: en), "📅")
    }

    func testStatusTitleSoonWithRoom() {
        let meeting = m(startIn: 11 * 60 + 30, location: "Room 3")
        XCTAssertEqual(Format.statusTitle(next: meeting, now: now, strings: en, timeZone: utc), "📅 Standup · in 12 min · 📍 Room 3")
        XCTAssertEqual(Format.statusTitle(next: meeting, now: now, strings: cs, timeZone: utc), "📅 Standup · za 12 min · 📍 Room 3")
    }

    func testStatusTitleLaterShowsClock() {
        let meeting = m(startIn: 2 * 3600)
        XCTAssertEqual(Format.statusTitle(next: meeting, now: now, strings: en, timeZone: utc), "📅 Standup · at 10:00")
        XCTAssertEqual(Format.statusTitle(next: meeting, now: now, strings: cs, timeZone: utc), "📅 Standup · v 10:00")
    }

    func testStatusTitleTruncatesLongName() {
        let meeting = m(String(repeating: "x", count: 40), startIn: 600)
        XCTAssertTrue(Format.statusTitle(next: meeting, now: now, strings: en).contains(String(repeating: "x", count: 23) + "…"))
    }

    func testMenuLine() {
        let meeting = m(startIn: 3600, location: "Room 3", notes: "https://zoom.us/j/1")
        XCTAssertEqual(Format.menuLine(meeting, now: now, isPast: false, strings: en, timeZone: utc), "9:00   Standup   📍 Room 3  🎥")
        let running = m(startIn: -60)
        XCTAssertEqual(Format.menuLine(running, now: now, isPast: false, strings: en, timeZone: utc), "▶︎ 7:59   Standup")
        XCTAssertFalse(Format.menuLine(running, now: now, isPast: true, strings: en, timeZone: utc).hasPrefix("▶︎"))
    }

    func testMenuLineUntitled() {
        XCTAssertEqual(Format.menuLine(m("", startIn: 3600), now: now, isPast: false, strings: cs, timeZone: utc), "9:00   (bez názvu)")
    }

    func testDayHeader() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = utc
        XCTAssertEqual(Format.dayHeader(now.addingTimeInterval(3600), now: now, strings: en, calendar: cal), "Today")
        XCTAssertEqual(Format.dayHeader(now.addingTimeInterval(86400), now: now, strings: cs, calendar: cal), "Zítra")
        XCTAssertEqual(Format.dayHeader(now.addingTimeInterval(-86400), now: now, strings: cs, calendar: cal), "Včera")
        XCTAssertEqual(Format.dayHeader(now.addingTimeInterval(3 * 86400), now: now, strings: en, calendar: cal), "Later")
    }
}
