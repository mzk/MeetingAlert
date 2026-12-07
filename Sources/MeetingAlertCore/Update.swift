import Foundation

/// Semantic version ("v1.2.3", "1.2", "1.2.3-beta" → 1.2.3). Missing parts count as 0.
public struct Version: Comparable, CustomStringConvertible {
    public let parts: [Int]

    public init?(_ string: String) {
        var s = string.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.first == "v" || s.first == "V" { s.removeFirst() }
        if let i = s.firstIndex(where: { $0 == "-" || $0 == "+" }) { s = String(s[..<i]) }
        let comps = s.split(separator: ".", omittingEmptySubsequences: false)
        guard !comps.isEmpty, comps.count <= 4 else { return nil }
        var p: [Int] = []
        for c in comps {
            guard let n = Int(c), n >= 0 else { return nil }
            p.append(n)
        }
        while p.count < 3 { p.append(0) }
        parts = p
    }

    private static func compare(_ a: Version, _ b: Version) -> Int {
        for i in 0..<max(a.parts.count, b.parts.count) {
            let x = i < a.parts.count ? a.parts[i] : 0
            let y = i < b.parts.count ? b.parts[i] : 0
            if x != y { return x < y ? -1 : 1 }
        }
        return 0
    }

    public static func < (a: Version, b: Version) -> Bool { compare(a, b) < 0 }
    public static func == (a: Version, b: Version) -> Bool { compare(a, b) == 0 }

    public var description: String { parts.map(String.init).joined(separator: ".") }
}

/// A published release, as read from the GitHub API.
public struct ReleaseInfo: Equatable {
    public let tag: String
    public let version: Version
    /// Release page on github.com.
    public let pageURL: URL
    /// Direct link to MeetingAlert.dmg, if the release has one.
    public let downloadURL: URL?
    /// Release notes (Markdown).
    public let notes: String

    /// The "What's new" part of the notes as plain text, shortened for a dialog.
    public var whatsNew: String { UpdateCheck.whatsNew(notes) }
}

/// Daily check for a newer release on GitHub. Sends one anonymous GET request, nothing else.
public enum UpdateCheck {
    public static let repository = "mzk/MeetingAlert"
    public static let latestReleaseAPI = URL(string: "https://api.github.com/repos/\(repository)/releases/latest")!
    public static let checkInterval: TimeInterval = 24 * 3600

    /// True when the last successful check is older than a day (or never happened, or the clock went back).
    public static func isDue(lastCheck: Date?, now: Date) -> Bool {
        guard let last = lastCheck else { return true }
        return now.timeIntervalSince(last) >= checkInterval || now < last
    }

    /// Returns the release only if it is newer than the running version.
    public static func newer(_ release: ReleaseInfo, than current: Version) -> ReleaseInfo? {
        release.version > current ? release : nil
    }

    private struct GitHubRelease: Decodable {
        struct Asset: Decodable {
            let name: String
            let browser_download_url: String
        }
        let tag_name: String
        let html_url: String
        let body: String?
        let draft: Bool?
        let prerelease: Bool?
        let assets: [Asset]?
    }

    /// Only links inside this repository on github.com are accepted, whatever the API returns.
    static func isTrustedLink(_ url: URL) -> Bool {
        guard url.scheme == "https", url.host?.lowercased() == "github.com", url.user == nil else { return false }
        return url.path.lowercased().hasPrefix("/\(repository.lowercased())/")
    }

    /// Parses the GitHub "latest release" response. Drafts, pre-releases and foreign links are rejected.
    public static func parse(_ data: Data) -> ReleaseInfo? {
        guard let r = try? JSONDecoder().decode(GitHubRelease.self, from: data),
              r.draft != true, r.prerelease != true,
              let version = Version(r.tag_name),
              let page = URL(string: r.html_url), isTrustedLink(page) else { return nil }
        let dmg = r.assets?
            .first { $0.name == "MeetingAlert.dmg" }
            .flatMap { URL(string: $0.browser_download_url) }
            .flatMap { isTrustedLink($0) ? $0 : nil }
        return ReleaseInfo(tag: r.tag_name, version: version, pageURL: page, downloadURL: dmg, notes: r.body ?? "")
    }

    /// Text before the first "---" line, without Markdown markup, shortened to `maxLength`.
    public static func whatsNew(_ notes: String, maxLength: Int = 900) -> String {
        let normalized = notes.replacingOccurrences(of: "\r\n", with: "\n")
        var lines: [String] = []
        for raw in normalized.components(separatedBy: "\n") {
            let line = raw.trimmingCharacters(in: .whitespaces)
            if line == "---" { break }
            var clean = line
            while clean.hasPrefix("#") { clean.removeFirst() }
            clean = clean.replacingOccurrences(of: "**", with: "").replacingOccurrences(of: "`", with: "")
            if clean.hasPrefix("- ") || clean.hasPrefix("* ") { clean = "• " + clean.dropFirst(2) }
            lines.append(clean.trimmingCharacters(in: .whitespaces))
        }
        var text = lines.joined(separator: "\n")
        while text.contains("\n\n\n") { text = text.replacingOccurrences(of: "\n\n\n", with: "\n\n") }
        text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return Format.truncate(text, max: maxLength)
    }
}
