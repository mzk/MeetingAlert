import Foundation

/// Text formatting shared by the menu bar, the menu and the alert.
public enum Format {
    public static func truncate(_ s: String, max: Int) -> String {
        guard max > 1, s.count > max else { return s }
        return String(s.prefix(max - 1)) + "…"
    }

    public static func time(_ date: Date, timeZone: TimeZone = .current) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = timeZone
        f.dateFormat = "H:mm"
        return f.string(from: date)
    }

    /// "1:05" style countdown and whether the meeting already started.
    public static func countdown(secondsUntilStart dt: TimeInterval) -> (text: String, started: Bool) {
        let started = dt <= 0
        let s = Int(started ? (-dt).rounded(.down) : dt.rounded(.up))
        return (String(format: "%d:%02d", s / 60, s % 60), started)
    }

    /// "🎥 Zoom" for a known meeting service, "🔗 example.com" for any other link.
    public static func linkText(_ link: JoinLink) -> String {
        (link.isKnownService ? "🎥 " : "🔗 ") + link.label
    }

    /// Where to go: "📍 room", or the link for online-only meetings.
    public static func whereText(_ m: Meeting, maxPlace: Int = 30) -> String? {
        if let p = m.place { return "📍 " + truncate(p, max: maxPlace) }
        if let l = m.joinLink { return linkText(l) }
        return nil
    }

    /// Menu bar title, e.g. "📅 Standup · in 12 min · 📍 Room 3".
    public static func statusTitle(next: Meeting?, now: Date, strings: Strings, timeZone: TimeZone = .current) -> String {
        guard let next else { return "📅" }
        let name = truncate(next.title.isEmpty ? strings.untitled : next.title, max: 24)
        let mins = Int((next.start.timeIntervalSince(now) / 60).rounded(.up))
        let when = mins < 60 ? strings.inMinutes(max(mins, 0)) : strings.at(time(next.start, timeZone: timeZone))
        var title = "📅 \(name) · \(when)"
        if let w = whereText(next) { title += " · \(w)" }
        return title
    }

    /// One line of the dropdown list, e.g. "▶︎ 9:30   Standup   📍 Room 3  🎥".
    public static func menuLine(_ m: Meeting, now: Date, isPast: Bool, strings: Strings, timeZone: TimeZone = .current) -> String {
        let running = (!isPast && m.start <= now) ? "▶︎ " : ""
        let place = m.place.map { "   📍 " + $0 } ?? ""
        let video = m.joinLink.map { $0.isKnownService ? "  🎥" : "  🔗" } ?? ""
        return "\(running)\(time(m.start, timeZone: timeZone))   \(m.title.isEmpty ? strings.untitled : m.title)\(place)\(video)"
    }

    /// Day header for the dropdown list.
    public static func dayHeader(_ date: Date, now: Date, strings: Strings, calendar: Calendar = .current) -> String {
        if calendar.isDate(date, inSameDayAs: now) { return strings.today }
        if let t = calendar.date(byAdding: .day, value: 1, to: now), calendar.isDate(date, inSameDayAs: t) { return strings.tomorrow }
        if let y = calendar.date(byAdding: .day, value: -1, to: now), calendar.isDate(date, inSameDayAs: y) { return strings.yesterday }
        return strings.later
    }
}
