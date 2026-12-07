import XCTest
@testable import MeetingAlertCore

final class MeetingTests: XCTestCase {
    func testRelevance() {
        let d = Date()
        XCTAssertTrue(Meeting(id: "a", title: "A", start: d, end: d).isRelevant)
        XCTAssertFalse(Meeting(id: "a", title: "A", start: d, end: d, isAllDay: true).isRelevant)
        XCTAssertFalse(Meeting(id: "a", title: "A", start: d, end: d, isCanceled: true).isRelevant)
        XCTAssertFalse(Meeting(id: "a", title: "A", start: d, end: d, isDeclined: true).isRelevant)
    }

    func testPlaceAndJoinURL() {
        let d = Date()
        let m = Meeting(id: "a", title: "A", start: d, end: d,
                        location: "https://meet.google.com/abc-defg-hij", notes: nil)
        XCTAssertNil(m.place)
        XCTAssertEqual(m.joinURL?.host, "meet.google.com")

        let room = Meeting(id: "b", title: "B", start: d, end: d, location: "Zasedačka Labe")
        XCTAssertEqual(room.place, "Zasedačka Labe")
        XCTAssertNil(room.joinURL)
    }
}
