import Foundation

/// A link to join a meeting. `service` is set only when the host is a known meeting service.
public struct JoinLink: Equatable, Hashable {
    public let url: URL
    /// "Google Meet", "Zoom", … or nil for any other https link.
    public let service: String?

    public init(url: URL, service: String?) {
        self.url = url
        self.service = service
    }

    /// True for recognised meeting services. Only these get the Enter shortcut in the alert.
    public var isKnownService: Bool { service != nil }

    /// Service name, or the host for unknown links, so the user sees where the link goes.
    public var label: String { service ?? (url.host?.lowercased() ?? url.absoluteString) }
}

/// Finds the meeting link in an event. Invites come from other people, so links are matched
/// strictly by host: lookalike domains (`notzoom.us`, `meet.google.com.evil.io`) are rejected.
public enum LinkFinder {
    struct Service {
        let name: String
        /// Host must equal one of these…
        let hosts: [String]
        /// …or be one of these domains or a subdomain of it.
        let domains: [String]
        /// Path must start with one of these (empty = any non-empty path).
        let pathPrefixes: [String]
    }

    static let services: [Service] = [
        Service(name: "Google Meet", hosts: ["meet.google.com"], domains: [], pathPrefixes: []),
        Service(name: "Zoom", hosts: [], domains: ["zoom.us"], pathPrefixes: ["/j/", "/my/", "/w/", "/s/"]),
        Service(name: "Microsoft Teams", hosts: ["teams.microsoft.com"], domains: [], pathPrefixes: ["/l/meetup-join/", "/meet/"]),
        Service(name: "Microsoft Teams", hosts: ["teams.live.com"], domains: [], pathPrefixes: ["/meet/"]),
        Service(name: "Webex", hosts: [], domains: ["webex.com"], pathPrefixes: []),
        Service(name: "Slack huddle", hosts: ["app.slack.com"], domains: [], pathPrefixes: ["/huddle/"]),
        Service(name: "Whereby", hosts: ["whereby.com"], domains: [], pathPrefixes: []),
    ]

    private static let urlRegex = try! NSRegularExpression(pattern: #"https?://[^\s"<>]+"#, options: [.caseInsensitive])
    private static let trailingJunk = CharacterSet(charactersIn: ".,;:!?)]}'")

    /// All http(s) URLs in a text, in order of appearance.
    static func urls(in text: String) -> [URL] {
        urlRegex.matches(in: text, range: NSRange(text.startIndex..., in: text)).compactMap { m in
            guard let r = Range(m.range, in: text) else { return nil }
            let s = String(text[r]).trimmingCharacters(in: trailingJunk)
            return URL(string: s)
        }
    }

    /// The known meeting service for a URL, or nil. Requires https, no user info, exact host match.
    public static func service(for url: URL) -> String? {
        guard url.scheme?.lowercased() == "https", url.user == nil, url.password == nil,
              let host = url.host?.lowercased() else { return nil }
        let path = url.path
        for s in services {
            let hostOK = s.hosts.contains(host) || s.domains.contains { host == $0 || host.hasSuffix("." + $0) }
            guard hostOK else { continue }
            let pathOK = s.pathPrefixes.isEmpty ? path.count > 1 : s.pathPrefixes.contains { path.lowercased().hasPrefix($0) }
            if pathOK { return s.name }
        }
        return nil
    }

    /// Looks into the event URL, location and notes (in that order) for a known meeting service.
    /// Falls back to the event's own URL field when it is https (shown as an unknown link).
    /// Plain http links and links in location/notes that are not known services are ignored.
    public static func find(url: URL?, location: String?, notes: String?) -> JoinLink? {
        let texts: [String] = [url?.absoluteString, location, notes].compactMap { $0 }
        for t in texts {
            for u in urls(in: t) {
                if let name = service(for: u) { return JoinLink(url: u, service: name) }
            }
        }
        if let u = url, u.scheme?.lowercased() == "https", u.user == nil, u.host != nil {
            return JoinLink(url: u, service: nil)
        }
        return nil
    }

    /// The location as a place to go, or nil when it is empty or only a link.
    public static func placeText(_ location: String?) -> String? {
        guard let loc = location?.trimmingCharacters(in: .whitespacesAndNewlines), !loc.isEmpty else { return nil }
        if loc.lowercased().hasPrefix("http") { return nil }
        return loc
    }
}
