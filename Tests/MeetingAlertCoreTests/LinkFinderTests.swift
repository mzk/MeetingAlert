import Foundation
import Testing
@testable import MeetingAlertCore

@Suite struct LinkFinderTests {
    @Test func googleMeetInLocation() throws {
        let u = try #require(LinkFinder.find(url: nil, location: "https://meet.google.com/abc-defg-hij", notes: nil))
        #expect(u.absoluteString == "https://meet.google.com/abc-defg-hij")
        #expect(LinkFinder.serviceName(u) == "Google Meet")
    }

    @Test func zoomInNotes() throws {
        let notes = "Join here:\nhttps://acme.zoom.us/j/123456789?pwd=abc123 \nThanks"
        let u = try #require(LinkFinder.find(url: nil, location: "Room 1", notes: notes))
        #expect(u.absoluteString == "https://acme.zoom.us/j/123456789?pwd=abc123")
        #expect(LinkFinder.serviceName(u) == "Zoom")
    }

    @Test func teamsInHTMLNotesStopsAtAngleBracket() throws {
        let notes = "<a href=\"x\"><https://teams.microsoft.com/l/meetup-join/19%3ameeting_abc%40thread.v2/0?context=%7b%7d></a>"
        let u = try #require(LinkFinder.find(url: nil, location: nil, notes: notes))
        #expect(u.absoluteString == "https://teams.microsoft.com/l/meetup-join/19%3ameeting_abc%40thread.v2/0?context=%7b%7d")
        #expect(LinkFinder.serviceName(u) == "Microsoft Teams")
    }

    @Test func knownServiceWinsOverPlainEventURL() {
        let u = LinkFinder.find(url: URL(string: "https://calendar.google.com/event?eid=1"),
                                location: nil,
                                notes: "Meet: https://meet.google.com/xyz-abcd-efg")
        #expect(u?.host == "meet.google.com")
    }

    @Test func fallsBackToHttpEventURL() throws {
        let u = try #require(LinkFinder.find(url: URL(string: "https://example.com/call"), location: "Room", notes: nil))
        #expect(u.absoluteString == "https://example.com/call")
        #expect(LinkFinder.serviceName(u) == "example.com")
    }

    @Test func ignoresNonHttpEventURL() {
        #expect(LinkFinder.find(url: URL(string: "message://abc"), location: nil, notes: nil) == nil)
    }

    @Test func noLink() {
        #expect(LinkFinder.find(url: nil, location: "Zasedačka 3", notes: "Agenda: Q1 plán") == nil)
    }

    @Test(arguments: [
        ("https://acme.webex.com/meet/jan", "Webex"),
        ("https://app.slack.com/huddle/T123/C456", "Slack huddle"),
        ("https://whereby.com/team-room", "Whereby"),
        ("https://teams.live.com/meet/9876", "Microsoft Teams"),
    ])
    func otherServices(link: String, name: String) throws {
        let u = try #require(LinkFinder.find(url: nil, location: nil, notes: "x \(link) y"))
        #expect(u.absoluteString == link)
        #expect(LinkFinder.serviceName(u) == name)
    }

    @Test func caseInsensitive() {
        #expect(LinkFinder.find(url: nil, location: "HTTPS://MEET.GOOGLE.COM/abc-defg-hij", notes: nil) != nil)
    }

    @Test func placeText() {
        #expect(LinkFinder.placeText("  Zasedačka Vltava  ") == "Zasedačka Vltava")
        #expect(LinkFinder.placeText("https://meet.google.com/abc-defg-hij") == nil)
        #expect(LinkFinder.placeText("   ") == nil)
        #expect(LinkFinder.placeText(nil) == nil)
        #expect(LinkFinder.placeText("Microsoft Teams Meeting") == "Microsoft Teams Meeting")
    }
}
