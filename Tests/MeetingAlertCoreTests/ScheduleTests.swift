import Foundation
import Testing
@testable import MeetingAlertCore

@Suite struct ScheduleTests {
    let now = Date(timeIntervalSince1970: 1_800_000_000)

    func meeting(_ id: String, startIn: TimeInterval, length: TimeInterval = 1800,
                 allDay: Bool = false, canceled: Bool = false, declined: Bool = false) -> Meeting {
        Meeting(id: id, title: id, start: now.addingTimeInterval(startIn), end: now.addingTimeInterval(startIn + length),
                isAllDay: allDay, isCanceled: canceled, isDeclined: declined)
    }

    // MARK: due

    @Test func dueWithinLead() {
        let ms = [meeting("a", startIn: 45), meeting("b", startIn: 61), meeting("c", startIn: 3600)]
        #expect(Schedule.due(ms, now: now, lead: 60, alreadyAlerted: []).map(\.id) == ["a"])
    }

    @Test func dueExactlyAtLeadBoundary() {
        #expect(Schedule.due([meeting("a", startIn: 60)], now: now, lead: 60, alreadyAlerted: []).count == 1)
    }

    @Test func dueRespectsLongerLead() {
        let ms = [meeting("a", startIn: 290)]
        #expect(Schedule.due(ms, now: now, lead: 60, alreadyAlerted: []).isEmpty)
        #expect(Schedule.due(ms, now: now, lead: 300, alreadyAlerted: []).count == 1)
    }

    @Test func dueSkipsAlreadyAlerted() {
        let a = meeting("a", startIn: 30)
        #expect(Schedule.due([a], now: now, lead: 60, alreadyAlerted: [a.occurrenceKey]).isEmpty)
    }

    @Test func recurringOccurrencesAreDistinct() {
        let today = meeting("standup", startIn: 30)
        let yesterday = meeting("standup", startIn: 30 - 86400)
        #expect(today.occurrenceKey != yesterday.occurrenceKey)
        #expect(Schedule.due([today], now: now, lead: 60, alreadyAlerted: [yesterday.occurrenceKey]).count == 1)
    }

    @Test func dueStillFiresShortlyAfterStart() {
        #expect(Schedule.due([meeting("a", startIn: -120)], now: now, lead: 60, alreadyAlerted: []).count == 1)
        #expect(Schedule.due([meeting("a", startIn: -181)], now: now, lead: 60, alreadyAlerted: []).isEmpty)
    }

    @Test func dueIgnoresIrrelevant() {
        let ms = [meeting("allday", startIn: 30, allDay: true),
                  meeting("canceled", startIn: 30, canceled: true),
                  meeting("declined", startIn: 30, declined: true)]
        #expect(Schedule.due(ms, now: now, lead: 60, alreadyAlerted: []).isEmpty)
    }

    @Test func dueReturnsSimultaneousMeetingsSorted() {
        let ms = [meeting("b", startIn: 50), meeting("a", startIn: 50), meeting("c", startIn: 20)]
        #expect(Schedule.due(ms, now: now, lead: 60, alreadyAlerted: []).map(\.id) == ["c", "a", "b"])
    }

    // MARK: upcoming / next / previous

    @Test func upcomingIncludesRunningExcludesEnded() {
        let ms = [meeting("ended", startIn: -3600, length: 1800),
                  meeting("running", startIn: -600),
                  meeting("later", startIn: 600)]
        #expect(Schedule.upcoming(ms, now: now).map(\.id) == ["running", "later"])
    }

    @Test func nextSkipsRunningAndRespectsHorizon() {
        let ms = [meeting("running", startIn: -600), meeting("soon", startIn: 900), meeting("far", startIn: 13 * 3600)]
        #expect(Schedule.next(ms, now: now)?.id == "soon")
        #expect(Schedule.next([meeting("far", startIn: 13 * 3600)], now: now) == nil)
    }

    @Test func previousIsLastEnded() {
        let ms = [meeting("early", startIn: -7200, length: 1800),
                  meeting("recent", startIn: -3600, length: 1800),
                  meeting("running", startIn: -600),
                  meeting("declinedRecent", startIn: -1800, length: 1500, declined: true)]
        #expect(Schedule.previous(ms, now: now)?.id == "recent")
    }

    @Test func previousLongEarlierMeetingEndingLater() {
        // A long meeting that started earlier but ended later counts as the previous one.
        let ms = [meeting("short", startIn: -3600, length: 600), meeting("long", startIn: -5400, length: 4800)]
        #expect(Schedule.previous(ms, now: now)?.id == "long")
    }

    @Test func previousRespectsLookback() {
        #expect(Schedule.previous([meeting("old", startIn: -90000, length: 1800)], now: now) == nil)
    }

    // MARK: current / endingSoon

    @Test func currentPicksRunningMeetingEndingFirst() {
        let ms = [meeting("block", startIn: -3600, length: 4 * 3600),
                  meeting("standup", startIn: -300, length: 900),
                  meeting("later", startIn: 600),
                  meeting("declined", startIn: -60, length: 120, declined: true)]
        #expect(Schedule.current(ms, now: now)?.id == "standup")
        #expect(Schedule.current([meeting("later", startIn: 600)], now: now) == nil)
        #expect(Schedule.current([meeting("ended", startIn: -1800, length: 1800)], now: now) == nil)
    }

    @Test func endingSoonWithinLead() {
        let ms = [meeting("ends4", startIn: -1560), meeting("ends6", startIn: -1440), meeting("notYet", startIn: 60)]
        #expect(Schedule.endingSoon(ms, now: now, lead: 300, alreadyReminded: []).map(\.id) == ["ends4"])
    }

    @Test func endingSoonOffWhenLeadIsNegative() {
        #expect(Schedule.endingSoon([meeting("a", startIn: -1700)], now: now, lead: -1, alreadyReminded: []).isEmpty)
    }

    @Test func endingSoonAtTheEnd() {
        let ms = [meeting("running", startIn: -1700), meeting("justEnded", startIn: -1805),
                  meeting("endedLongAgo", startIn: -1900)]
        #expect(Schedule.endingSoon(ms, now: now, lead: 0, alreadyReminded: []).map(\.id) == ["justEnded"])
        #expect(Schedule.endingSoon([meeting("exact", startIn: -1800)], now: now, lead: 0, alreadyReminded: []).count == 1)
    }

    @Test func endingSoonWithLeadIgnoresEndedMeetings() {
        #expect(Schedule.endingSoon([meeting("justEnded", startIn: -1805)], now: now, lead: 300,
                                    alreadyReminded: []).isEmpty)
    }

    @Test func endingSoonSkipsRemindedEndedAndShort() {
        let a = meeting("a", startIn: -1700)
        #expect(Schedule.endingSoon([a], now: now, lead: 300, alreadyReminded: [a.occurrenceKey]).isEmpty)
        #expect(Schedule.endingSoon([meeting("ended", startIn: -1800)], now: now, lead: 300, alreadyReminded: []).isEmpty)
        // A 5-minute meeting with a 5-minute reminder would be reminded right at the start.
        #expect(Schedule.endingSoon([meeting("short", startIn: -60, length: 300)], now: now, lead: 300,
                                    alreadyReminded: []).isEmpty)
        #expect(Schedule.endingSoon([meeting("x", startIn: -1700, canceled: true)], now: now, lead: 300,
                                    alreadyReminded: []).isEmpty)
    }
}
