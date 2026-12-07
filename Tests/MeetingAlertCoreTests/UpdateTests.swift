import Foundation
import Testing
@testable import MeetingAlertCore

@Suite struct VersionTests {
    @Test func parsing() {
        #expect(Version("v1.2.3")?.parts == [1, 2, 3])
        #expect(Version("1.2")?.parts == [1, 2, 0])
        #expect(Version("2")?.parts == [2, 0, 0])
        #expect(Version("1.4.0-beta.1")?.parts == [1, 4, 0])
        #expect(Version("") == nil)
        #expect(Version("abc") == nil)
        #expect(Version("1..2") == nil)
        #expect(Version("1.2.3.4.5") == nil)
    }

    @Test func comparison() {
        func v(_ s: String) -> Version { Version(s)! }
        #expect(v("v1.0.0") < v("v1.0.1"))
        #expect(v("1.9.0") < v("1.10.0"))
        #expect(v("1.2") == v("1.2.0"))
        #expect(v("1.2.0") == v("1.2.0.0"))
        #expect(!(v("2.0.0") < v("1.99.99")))
    }
}

@Suite struct UpdateCheckTests {
    let now = Date(timeIntervalSince1970: 1_800_000_000)

    func json(tag: String = "v1.3.0", html: String = "https://github.com/mzk/MeetingAlert/releases/tag/v1.3.0",
              dmg: String = "https://github.com/mzk/MeetingAlert/releases/download/v1.3.0/MeetingAlert.dmg",
              draft: Bool = false, prerelease: Bool = false, body: String = "## What's new\n- Faster\n\n---\nSHA") -> Data {
        let obj: [String: Any] = [
            "tag_name": tag, "html_url": html, "body": body, "draft": draft, "prerelease": prerelease,
            "assets": [["name": "MeetingAlert.zip", "browser_download_url": "https://github.com/mzk/MeetingAlert/releases/download/\(tag)/MeetingAlert.zip"],
                       ["name": "MeetingAlert.dmg", "browser_download_url": dmg]],
        ]
        return try! JSONSerialization.data(withJSONObject: obj)
    }

    @Test func isDue() {
        #expect(UpdateCheck.isDue(lastCheck: nil, now: now))
        #expect(!UpdateCheck.isDue(lastCheck: now.addingTimeInterval(-3600), now: now))
        #expect(UpdateCheck.isDue(lastCheck: now.addingTimeInterval(-24 * 3600), now: now))
        #expect(UpdateCheck.isDue(lastCheck: now.addingTimeInterval(3600), now: now)) // clock went back
    }

    @Test func parsesRelease() throws {
        let r = try #require(UpdateCheck.parse(json()))
        #expect(r.tag == "v1.3.0")
        #expect(r.version == Version("1.3.0"))
        #expect(r.pageURL.absoluteString == "https://github.com/mzk/MeetingAlert/releases/tag/v1.3.0")
        #expect(r.downloadURL?.lastPathComponent == "MeetingAlert.dmg")
    }

    @Test func rejectsDraftsAndPrereleases() {
        #expect(UpdateCheck.parse(json(draft: true)) == nil)
        #expect(UpdateCheck.parse(json(prerelease: true)) == nil)
    }

    @Test func rejectsBadTagOrGarbage() {
        #expect(UpdateCheck.parse(json(tag: "latest")) == nil)
        #expect(UpdateCheck.parse(Data("not json".utf8)) == nil)
    }

    @Test func rejectsLinksOutsideTheRepository() throws {
        #expect(UpdateCheck.parse(json(html: "https://evil.example/releases/tag/v1.3.0")) == nil)
        #expect(UpdateCheck.parse(json(html: "https://github.com/someone-else/MeetingAlert/releases/tag/v1.3.0")) == nil)
        #expect(UpdateCheck.parse(json(html: "http://github.com/mzk/MeetingAlert/releases/tag/v1.3.0")) == nil)
        // A foreign download link is dropped; the release page still works.
        let r = try #require(UpdateCheck.parse(json(dmg: "https://evil.example/MeetingAlert.dmg")))
        #expect(r.downloadURL == nil)
    }

    @Test func newerOnlyWhenNewer() throws {
        let r = try #require(UpdateCheck.parse(json(tag: "v1.3.0")))
        #expect(UpdateCheck.newer(r, than: Version("1.2.9")!) != nil)
        #expect(UpdateCheck.newer(r, than: Version("1.3.0")!) == nil)
        #expect(UpdateCheck.newer(r, than: Version("2.0.0")!) == nil)
    }

    @Test func whatsNewStopsAtRuleAndStripsMarkdown() {
        let notes = "## What's new / Co je nového\r\n\r\n**EN**\r\n- Faster alerts\r\n* `Fixed` bug\r\n\r\n\r\n\r\n---\r\n**SHA-256**\r\nabc"
        #expect(UpdateCheck.whatsNew(notes) == "What's new / Co je nového\n\nEN\n• Faster alerts\n• Fixed bug")
    }

    @Test func whatsNewIsShortened() {
        let long = String(repeating: "x", count: 2000)
        #expect(UpdateCheck.whatsNew(long, maxLength: 100).count == 100)
    }

    @Test func apiURLPointsToThisRepository() {
        #expect(UpdateCheck.latestReleaseAPI.absoluteString == "https://api.github.com/repos/mzk/MeetingAlert/releases/latest")
    }
}
