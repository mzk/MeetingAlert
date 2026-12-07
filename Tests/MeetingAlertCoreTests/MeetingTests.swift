import Foundation
import Testing
@testable import MeetingAlertCore

@Suite struct MeetingTests {
    @Test func relevance() {
        let d = Date()
        #expect(Meeting(id: "a", title: "A", start: d, end: d).isRelevant)
        #expect(!Meeting(id: "a", title: "A", start: d, end: d, isAllDay: true).isRelevant)
        #expect(!Meeting(id: "a", title: "A", start: d, end: d, isCanceled: true).isRelevant)
        #expect(!Meeting(id: "a", title: "A", start: d, end: d, isDeclined: true).isRelevant)
    }

    @Test func placeAndJoinURL() {
        let d = Date()
        let m = Meeting(id: "a", title: "A", start: d, end: d,
                        location: "https://meet.google.com/abc-defg-hij", notes: nil)
        #expect(m.place == nil)
        #expect(m.joinURL?.host == "meet.google.com")

        let room = Meeting(id: "b", title: "B", start: d, end: d, location: "Zasedačka Labe")
        #expect(room.place == "Zasedačka Labe")
        #expect(room.joinURL == nil)
    }
}
