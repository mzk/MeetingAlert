import Foundation
import Testing
@testable import MeetingAlertCore

@Suite struct LinkFinderTests {
    @Test func googleMeetInLocation() throws {
        let l = try #require(LinkFinder.find(url: nil, location: "https://meet.google.com/abc-defg-hij", notes: nil))
        #expect(l.url.absoluteString == "https://meet.google.com/abc-defg-hij")
        #expect(l.service == "Google Meet")
        #expect(l.isKnownService)
    }

    @Test func zoomInNotes() throws {
        let notes = "Join here:\nhttps://acme.zoom.us/j/123456789?pwd=abc123 \nThanks"
        let l = try #require(LinkFinder.find(url: nil, location: "Room 1", notes: notes))
        #expect(l.url.absoluteString == "https://acme.zoom.us/j/123456789?pwd=abc123")
        #expect(l.service == "Zoom")
    }

    @Test func teamsInHTMLNotesStopsAtAngleBracket() throws {
        let notes = "<a href=\"x\"><https://teams.microsoft.com/l/meetup-join/19%3ameeting_abc%40thread.v2/0?context=%7b%7d></a>"
        let l = try #require(LinkFinder.find(url: nil, location: nil, notes: notes))
        #expect(l.url.absoluteString == "https://teams.microsoft.com/l/meetup-join/19%3ameeting_abc%40thread.v2/0?context=%7b%7d")
        #expect(l.service == "Microsoft Teams")
    }

    @Test func trailingPunctuationIsTrimmed() throws {
        let l = try #require(LinkFinder.find(url: nil, location: nil, notes: "Link (https://meet.google.com/abc-defg-hij)."))
        #expect(l.url.absoluteString == "https://meet.google.com/abc-defg-hij")
    }

    @Test func knownServiceWinsOverPlainEventURL() {
        let l = LinkFinder.find(url: URL(string: "https://calendar.google.com/event?eid=1"),
                                location: nil,
                                notes: "Meet: https://meet.google.com/xyz-abcd-efg")
        #expect(l?.url.host == "meet.google.com")
        #expect(l?.isKnownService == true)
    }

    @Test func eventURLFallbackIsUnknownService() throws {
        let l = try #require(LinkFinder.find(url: URL(string: "https://example.com/call"), location: "Room", notes: nil))
        #expect(l.url.absoluteString == "https://example.com/call")
        #expect(l.service == nil)
        #expect(!l.isKnownService)
        #expect(l.label == "example.com")
    }

    @Test func rejectsPlainHttp() {
        #expect(LinkFinder.find(url: URL(string: "http://example.com/call"), location: nil, notes: nil) == nil)
        #expect(LinkFinder.find(url: nil, location: "http://meet.google.com/abc-defg-hij", notes: nil) == nil)
    }

    @Test func ignoresNonHttpEventURL() {
        #expect(LinkFinder.find(url: URL(string: "message://abc"), location: nil, notes: nil) == nil)
    }

    @Test func noLink() {
        #expect(LinkFinder.find(url: nil, location: "Zasedačka 3", notes: "Agenda: Q1 plán") == nil)
    }

    @Test func unknownLinksInNotesAreIgnored() {
        #expect(LinkFinder.find(url: nil, location: nil, notes: "Slides: https://docs.example.com/deck") == nil)
    }

    @Test(arguments: [
        "https://evil-webex.com/meet/jan",
        "https://notzoom.us/j/123",
        "https://zoom.us.attacker.io/j/123",
        "https://meet.google.com.attacker.io/abc-defg-hij",
        "https://meet.google.com@attacker.io/abc-defg-hij",
        "https://teams.microsoft.com.evil.net/l/meetup-join/1",
        "https://xwhereby.com/room",
    ])
    func lookalikeDomainsAreRejected(link: String) {
        // In notes: ignored completely.
        #expect(LinkFinder.find(url: nil, location: nil, notes: "Join \(link) now") == nil)
        // As the event's own URL: never labelled as a known service.
        if let u = URL(string: link) {
            #expect(LinkFinder.service(for: u) == nil)
            #expect(LinkFinder.find(url: u, location: nil, notes: nil)?.isKnownService != true)
        }
    }

    @Test func userInfoTrickIsNotAFallback() {
        // Host is attacker.io; the "meet.google.com" part is only a user name.
        #expect(LinkFinder.find(url: URL(string: "https://meet.google.com@attacker.io/x"), location: nil, notes: nil) == nil)
    }

    @Test func wrongPathOnKnownHostIsNotAMeeting() {
        #expect(LinkFinder.find(url: nil, location: nil, notes: "https://zoom.us/pricing") == nil)
        #expect(LinkFinder.find(url: nil, location: nil, notes: "https://meet.google.com/") == nil)
    }

    @Test(arguments: [
        ("https://acme.webex.com/meet/jan", "Webex"),
        ("https://app.slack.com/huddle/T123/C456", "Slack huddle"),
        ("https://whereby.com/team-room", "Whereby"),
        ("https://teams.live.com/meet/9876", "Microsoft Teams"),
        ("https://us02web.zoom.us/j/85012345678", "Zoom"),
        ("https://zoom.us/my/jan.novak", "Zoom"),
    ])
    func otherServices(link: String, name: String) throws {
        let l = try #require(LinkFinder.find(url: nil, location: nil, notes: "x \(link) y"))
        #expect(l.url.absoluteString == link)
        #expect(l.service == name)
    }

    @Test func caseInsensitive() {
        #expect(LinkFinder.find(url: nil, location: "HTTPS://MEET.GOOGLE.COM/abc-defg-hij", notes: nil)?.service == "Google Meet")
    }

    @Test func placeText() {
        #expect(LinkFinder.placeText("  Zasedačka Vltava  ") == "Zasedačka Vltava")
        #expect(LinkFinder.placeText("https://meet.google.com/abc-defg-hij") == nil)
        #expect(LinkFinder.placeText("   ") == nil)
        #expect(LinkFinder.placeText(nil) == nil)
        #expect(LinkFinder.placeText("Microsoft Teams Meeting") == "Microsoft Teams Meeting")
    }
}
