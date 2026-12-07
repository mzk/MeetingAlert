import XCTest
@testable import MeetingAlertCore

final class LinkFinderTests: XCTestCase {
    func testGoogleMeetInLocation() {
        let u = LinkFinder.find(url: nil, location: "https://meet.google.com/abc-defg-hij", notes: nil)
        XCTAssertEqual(u?.absoluteString, "https://meet.google.com/abc-defg-hij")
        XCTAssertEqual(LinkFinder.serviceName(u!), "Google Meet")
    }

    func testZoomInNotes() {
        let notes = "Join here:\nhttps://acme.zoom.us/j/123456789?pwd=abc123 \nThanks"
        let u = LinkFinder.find(url: nil, location: "Room 1", notes: notes)
        XCTAssertEqual(u?.absoluteString, "https://acme.zoom.us/j/123456789?pwd=abc123")
        XCTAssertEqual(LinkFinder.serviceName(u!), "Zoom")
    }

    func testTeamsInHTMLNotesStopsAtAngleBracket() {
        let notes = "<a href=\"x\"><https://teams.microsoft.com/l/meetup-join/19%3ameeting_abc%40thread.v2/0?context=%7b%7d></a>"
        let u = LinkFinder.find(url: nil, location: nil, notes: notes)
        XCTAssertEqual(u?.absoluteString, "https://teams.microsoft.com/l/meetup-join/19%3ameeting_abc%40thread.v2/0?context=%7b%7d")
        XCTAssertEqual(LinkFinder.serviceName(u!), "Microsoft Teams")
    }

    func testKnownServiceWinsOverPlainEventURL() {
        let u = LinkFinder.find(url: URL(string: "https://calendar.google.com/event?eid=1"),
                                location: nil,
                                notes: "Meet: https://meet.google.com/xyz-abcd-efg")
        XCTAssertEqual(u?.host, "meet.google.com")
    }

    func testFallsBackToHttpEventURL() {
        let u = LinkFinder.find(url: URL(string: "https://example.com/call"), location: "Room", notes: nil)
        XCTAssertEqual(u?.absoluteString, "https://example.com/call")
        XCTAssertEqual(LinkFinder.serviceName(u!), "example.com")
    }

    func testIgnoresNonHttpEventURL() {
        XCTAssertNil(LinkFinder.find(url: URL(string: "message://abc"), location: nil, notes: nil))
    }

    func testNoLink() {
        XCTAssertNil(LinkFinder.find(url: nil, location: "Zasedačka 3", notes: "Agenda: Q1 plán"))
    }

    func testOtherServices() {
        let cases: [(String, String)] = [
            ("https://acme.webex.com/meet/jan", "Webex"),
            ("https://app.slack.com/huddle/T123/C456", "Slack huddle"),
            ("https://whereby.com/team-room", "Whereby"),
            ("https://teams.live.com/meet/9876", "Microsoft Teams"),
        ]
        for (link, name) in cases {
            let u = LinkFinder.find(url: nil, location: nil, notes: "x \(link) y")
            XCTAssertEqual(u?.absoluteString, link)
            XCTAssertEqual(LinkFinder.serviceName(u!), name)
        }
    }

    func testCaseInsensitive() {
        let u = LinkFinder.find(url: nil, location: "HTTPS://MEET.GOOGLE.COM/abc-defg-hij", notes: nil)
        XCTAssertNotNil(u)
    }

    func testPlaceText() {
        XCTAssertEqual(LinkFinder.placeText("  Zasedačka Vltava  "), "Zasedačka Vltava")
        XCTAssertNil(LinkFinder.placeText("https://meet.google.com/abc-defg-hij"))
        XCTAssertNil(LinkFinder.placeText("   "))
        XCTAssertNil(LinkFinder.placeText(nil))
        XCTAssertEqual(LinkFinder.placeText("Microsoft Teams Meeting"), "Microsoft Teams Meeting")
    }
}
