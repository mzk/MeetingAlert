import Foundation
import Testing
@testable import MeetingAlertCore

@Suite struct StringsTests {
    @Test func languageDetection() {
        #expect(Language.from(preferredLanguages: ["cs-CZ", "en-US"]) == .cs)
        #expect(Language.from(preferredLanguages: ["cs"]) == .cs)
        #expect(Language.from(preferredLanguages: ["en-GB", "cs-CZ"]) == .en)
        #expect(Language.from(preferredLanguages: ["de-DE"]) == .en)
        #expect(Language.from(preferredLanguages: []) == .en)
    }

    @Test func translationsDifferAndAreNotEmpty() {
        let en = Strings(.en), cs = Strings(.cs)
        let pairs: [(String, String)] = [
            (en.startsIn, cs.startsIn), (en.startedAgo, cs.startedAgo), (en.join, cs.join), (en.dismiss, cs.dismiss),
            (en.today, cs.today), (en.tomorrow, cs.tomorrow), (en.yesterday, cs.yesterday),
            (en.noAccess, cs.noAccess), (en.testAlert, cs.testAlert), (en.alertBefore, cs.alertBefore),
            (en.launchAtLogin, cs.launchAtLogin), (en.quit, cs.quit), (en.inMinutes(5), cs.inMinutes(5)),
            (en.remindBeforeEnd, cs.remindBeforeEnd), (en.off, cs.off), (en.tryIt, cs.tryIt),
            (en.lasting("5 min"), cs.lasting("5 min")), (en.left("5 min"), cs.left("5 min")),
            (en.endsIn("5 min"), cs.endsIn("5 min")), (en.endsAt("9:45"), cs.endsAt("9:45")), (en.nextUp, cs.nextUp), (en.endsNow, cs.endsNow), (en.atTheEnd, cs.atTheEnd),
        ]
        for (a, b) in pairs {
            #expect(!a.isEmpty)
            #expect(!b.isEmpty)
            #expect(a != b)
        }
    }

    @Test func parameterised() {
        #expect(Strings(.en).calendars(active: 2, total: 5) == "Calendars (2/5)")
        #expect(Strings(.cs).calendars(active: 2, total: 5) == "Kalendáře (2/5)")
        #expect(Strings(.en).at("9:30") == "at 9:30")
        #expect(Strings(.cs).inMinutes(3) == "za 3 min")
        #expect(Strings(.en).openLink("example.com") == "Open link: example.com")
        #expect(Strings(.cs).openLink("example.com") == "Otevřít odkaz: example.com")
    }
}
