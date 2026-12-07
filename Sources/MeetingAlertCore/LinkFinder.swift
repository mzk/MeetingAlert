import Foundation

/// Detects online-meeting links (Google Meet, Zoom, Teams, Webex, Slack, Whereby) in event fields.
public enum LinkFinder {
    static let patterns: [String] = [
        #"https://meet\.google\.com/[a-z0-9\-]+"#,
        #"https://[\w.\-]*zoom\.us/(j|my|w)/[^\s"<>]+"#,
        #"https://teams\.microsoft\.com/l/meetup-join/[^\s"<>]+"#,
        #"https://teams\.live\.com/meet/[^\s"<>]+"#,
        #"https://[\w.\-]*webex\.com/[^\s"<>]+"#,
        #"https://app\.slack\.com/huddle/[^\s"<>]+"#,
        #"https://whereby\.com/[^\s"<>]+"#,
    ]

    private static let regexes: [NSRegularExpression] = patterns.compactMap {
        try? NSRegularExpression(pattern: $0, options: [.caseInsensitive])
    }

    /// Looks into the event URL, location and notes (in that order) for a known meeting link.
    /// Falls back to the event URL when it is http(s).
    public static func find(url: URL?, location: String?, notes: String?) -> URL? {
        let texts: [String] = [url?.absoluteString, location, notes].compactMap { $0 }
        for re in regexes {
            for t in texts {
                if let m = re.firstMatch(in: t, range: NSRange(t.startIndex..., in: t)),
                   let r = Range(m.range, in: t),
                   let u = URL(string: String(t[r])) {
                    return u
                }
            }
        }
        if let u = url, let s = u.scheme?.lowercased(), s == "http" || s == "https" { return u }
        return nil
    }

    /// Human-readable service name for a meeting link.
    public static func serviceName(_ url: URL) -> String {
        let h = url.host?.lowercased() ?? ""
        if h.contains("meet.google") { return "Google Meet" }
        if h.contains("zoom.us") { return "Zoom" }
        if h.contains("teams") { return "Microsoft Teams" }
        if h.contains("webex") { return "Webex" }
        if h.contains("slack") { return "Slack huddle" }
        if h.contains("whereby") { return "Whereby" }
        return h.isEmpty ? url.absoluteString : h
    }

    /// The location as a place to go, or nil when it is empty or only a link.
    public static func placeText(_ location: String?) -> String? {
        guard let loc = location?.trimmingCharacters(in: .whitespacesAndNewlines), !loc.isEmpty else { return nil }
        if loc.lowercased().hasPrefix("http") { return nil }
        return loc
    }
}
