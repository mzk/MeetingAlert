import XCTest
@testable import MeetingAlertCore

final class StringsTests: XCTestCase {
    func testLanguageDetection() {
        XCTAssertEqual(Language.from(preferredLanguages: ["cs-CZ", "en-US"]), .cs)
        XCTAssertEqual(Language.from(preferredLanguages: ["cs"]), .cs)
        XCTAssertEqual(Language.from(preferredLanguages: ["en-GB", "cs-CZ"]), .en)
        XCTAssertEqual(Language.from(preferredLanguages: ["de-DE"]), .en)
        XCTAssertEqual(Language.from(preferredLanguages: []), .en)
    }

    func testTranslationsDifferAndAreNotEmpty() {
        let en = Strings(.en), cs = Strings(.cs)
        let pairs: [(String, String)] = [
            (en.startsIn, cs.startsIn), (en.startedAgo, cs.startedAgo), (en.join, cs.join), (en.dismiss, cs.dismiss),
            (en.today, cs.today), (en.tomorrow, cs.tomorrow), (en.yesterday, cs.yesterday),
            (en.noAccess, cs.noAccess), (en.testAlert, cs.testAlert), (en.alertBefore, cs.alertBefore),
            (en.launchAtLogin, cs.launchAtLogin), (en.quit, cs.quit), (en.inMinutes(5), cs.inMinutes(5)),
        ]
        for (a, b) in pairs {
            XCTAssertFalse(a.isEmpty)
            XCTAssertFalse(b.isEmpty)
            XCTAssertNotEqual(a, b)
        }
    }

    func testParameterised() {
        XCTAssertEqual(Strings(.en).calendars(active: 2, total: 5), "Calendars (2/5)")
        XCTAssertEqual(Strings(.cs).calendars(active: 2, total: 5), "Kalendáře (2/5)")
        XCTAssertEqual(Strings(.en).at("9:30"), "at 9:30")
        XCTAssertEqual(Strings(.cs).inMinutes(3), "za 3 min")
    }
}
