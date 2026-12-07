import XCTest
@testable import MeetingAlertCore

final class ScheduleTests: XCTestCase {
    let now = Date(timeIntervalSince1970: 1_800_000_000)

    func meeting(_ id: String, startIn: TimeInterval, length: TimeInterval = 1800,
                 allDay: Bool = false, canceled: Bool = false, declined: Bool = false) -> Meeting {
        Meeting(id: id, title: id, start: now.addingTimeInterval(startIn), end: now.addingTimeInterval(startIn + length),
                isAllDay: allDay, isCanceled: canceled, isDeclined: declined)
    }

    // MARK: due

    func testDueWithinLead() {
        let ms = [meeting("a", startIn: 45), meeting("b", startIn: 61), meeting("c", startIn: 3600)]
        XCTAssertEqual(Schedule.due(ms, now: now, lead: 60, alreadyAlerted: []).map(\.id), ["a"])
    }

    func testDueExactlyAtLeadBoundary() {
        XCTAssertEqual(Schedule.due([meeting("a", startIn: 60)], now: now, lead: 60, alreadyAlerted: []).count, 1)
    }

    func testDueRespectsLongerLead() {
        let ms = [meeting("a", startIn: 290)]
        XCTAssertTrue(Schedule.due(ms, now: now, lead: 60, alreadyAlerted: []).isEmpty)
        XCTAssertEqual(Schedule.due(ms, now: now, lead: 300, alreadyAlerted: []).count, 1)
    }

    func testDueSkipsAlreadyAlerted() {
        let a = meeting("a", startIn: 30)
        XCTAssertTrue(Schedule.due([a], now: now, lead: 60, alreadyAlerted: [a.occurrenceKey]).isEmpty)
    }

    func testRecurringOccurrencesAreDistinct() {
        let today = meeting("standup", startIn: 30)
        let yesterday = meeting("standup", startIn: 30 - 86400)
        XCTAssertNotEqual(today.occurrenceKey, yesterday.occurrenceKey)
        XCTAssertEqual(Schedule.due([today], now: now, lead: 60, alreadyAlerted: [yesterday.occurrenceKey]).count, 1)
    }

    func testDueStillFiresShortlyAfterStart() {
        XCTAssertEqual(Schedule.due([meeting("a", startIn: -120)], now: now, lead: 60, alreadyAlerted: []).count, 1)
        XCTAssertTrue(Schedule.due([meeting("a", startIn: -181)], now: now, lead: 60, alreadyAlerted: []).isEmpty)
    }

    func testDueIgnoresIrrelevant() {
        let ms = [meeting("allday", startIn: 30, allDay: true),
                  meeting("canceled", startIn: 30, canceled: true),
                  meeting("declined", startIn: 30, declined: true)]
        XCTAssertTrue(Schedule.due(ms, now: now, lead: 60, alreadyAlerted: []).isEmpty)
    }

    func testDueReturnsSimultaneousMeetingsSorted() {
        let ms = [meeting("b", startIn: 50), meeting("a", startIn: 50), meeting("c", startIn: 20)]
        XCTAssertEqual(Schedule.due(ms, now: now, lead: 60, alreadyAlerted: []).map(\.id), ["c", "a", "b"])
    }

    // MARK: upcoming / next / previous

    func testUpcomingIncludesRunningExcludesEnded() {
        let ms = [meeting("ended", startIn: -3600, length: 1800),
                  meeting("running", startIn: -600),
                  meeting("later", startIn: 600)]
        XCTAssertEqual(Schedule.upcoming(ms, now: now).map(\.id), ["running", "later"])
    }

    func testNextSkipsRunningAndRespectsHorizon() {
        let ms = [meeting("running", startIn: -600), meeting("soon", startIn: 900), meeting("far", startIn: 13 * 3600)]
        XCTAssertEqual(Schedule.next(ms, now: now)?.id, "soon")
        XCTAssertNil(Schedule.next([meeting("far", startIn: 13 * 3600)], now: now))
    }

    func testPreviousIsLastEnded() {
        let ms = [meeting("early", startIn: -7200, length: 1800),
                  meeting("recent", startIn: -3600, length: 1800),
                  meeting("running", startIn: -600),
                  meeting("declinedRecent", startIn: -1800, length: 1500, declined: true)]
        XCTAssertEqual(Schedule.previous(ms, now: now)?.id, "recent")
    }

    func testPreviousLongEarlierMeetingEndingLater() {
        // A long meeting that started earlier but ended later counts as the previous one.
        let ms = [meeting("short", startIn: -3600, length: 600), meeting("long", startIn: -5400, length: 4800)]
        XCTAssertEqual(Schedule.previous(ms, now: now)?.id, "long")
    }

    func testPreviousRespectsLookback() {
        XCTAssertNil(Schedule.previous([meeting("old", startIn: -90000, length: 1800)], now: now))
    }
}
