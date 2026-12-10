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

    /// "45 min", "1 h", "1 h 30 min" (the same in English and Czech).
    public static func duration(minutes: Int) -> String {
        let mins = max(0, minutes)
        if mins < 60 { return "\(mins) min" }
        return mins % 60 == 0 ? "\(mins / 60) h" : "\(mins / 60) h \(mins % 60) min"
    }

    /// How long the meeting lasts, rounded to whole minutes.
    public static func length(_ m: Meeting) -> String {
        duration(minutes: Int((m.end.timeIntervalSince(m.start) / 60).rounded()))
    }

    /// Time left until `date`, in whole minutes rounded up, so it changes once a minute.
    public static func left(until date: Date, now: Date) -> String {
        duration(minutes: Int((date.timeIntervalSince(now) / 60).rounded(.up)))
    }

    private static func name(_ m: Meeting, _ strings: Strings, max: Int = 24) -> String {
        truncate(m.title.isEmpty ? strings.untitled : m.title, max: max)
    }

    /// "in 12 min" within the hour, "at 14:00" after that.
    private static func when(_ m: Meeting, now: Date, strings: Strings, timeZone: TimeZone) -> String {
        let mins = Int((m.start.timeIntervalSince(now) / 60).rounded(.up))
        return mins < 60 ? strings.inMinutes(max(mins, 0)) : strings.at(time(m.start, timeZone: timeZone))
    }

    /// Menu bar title, e.g. "📅 Standup · in 12 min · for 15 min · 📍 Room 3".
    public static func statusTitle(next: Meeting?, now: Date, strings: Strings, timeZone: TimeZone = .current) -> String {
        guard let next else { return "📅" }
        var title = "📅 \(name(next, strings)) · \(when(next, now: now, strings: strings, timeZone: timeZone))"
        title += " · " + strings.lasting(length(next))
        if let w = whereText(next) { title += " · \(w)" }
        return title
    }

    /// How long after the start the running meeting still shows where it is (you may still be on the way).
    public static let placeVisibleAfterStart: TimeInterval = 5 * 60

    /// The running meeting, e.g. "▶︎ Standup · 12 min left · 📍 Room 3". The place is dropped
    /// `placeVisibleAfterStart` after the start.
    public static func runningTitle(_ m: Meeting, now: Date, strings: Strings) -> String {
        var title = "▶︎ \(name(m, strings)) · \(strings.left(left(until: m.end, now: now)))"
        if now.timeIntervalSince(m.start) < placeVisibleAfterStart, let w = whereText(m) { title += " · \(w)" }
        return title
    }

    /// One-line menu bar title: the running meeting if there is one, otherwise the next one.
    public static func menuBarTitle(current: Meeting?, next: Meeting?, now: Date, strings: Strings,
                                    timeZone: TimeZone = .current) -> String {
        if let current { return runningTitle(current, now: now, strings: strings) }
        return statusTitle(next: next, now: now, strings: strings, timeZone: timeZone)
    }

    /// Text of the small reminder shown before a meeting ends.
    public static func endReminder(_ m: Meeting, next: Meeting?, now: Date, strings: Strings,
                                   timeZone: TimeZone = .current) -> (headline: String, title: String, next: String?) {
        var nextLine: String?
        if let next, next.start > now, next.start.timeIntervalSince(now) < 3600 {
            nextLine = strings.nextUp + name(next, strings, max: 40) + " · "
                + when(next, now: now, strings: strings, timeZone: timeZone)
            if let w = whereText(next) { nextLine! += " · \(w)" }
        }
        let minutesLeft = Int((m.end.timeIntervalSince(now) / 60).rounded(.up))
        return (minutesLeft > 0 ? strings.endsIn(duration(minutes: minutesLeft)) : strings.endsNow,
                m.title.isEmpty ? strings.untitled : m.title,
                nextLine)
    }

    /// One line of the dropdown list, e.g. "9:30   Standup · 15 min   📍 Room 3  🎥". A running
    /// meeting has no length here: `menuDetail` adds a second line with the time left.
    public static func menuLine(_ m: Meeting, now: Date, isPast: Bool, strings: Strings, timeZone: TimeZone = .current) -> String {
        let running = !isPast && m.start <= now
        let mark = running ? "▶︎ " : ""
        let info = running ? "" : " · " + length(m)
        let place = m.place.map { "   📍 " + $0 } ?? ""
        let video = m.joinLink.map { $0.isKnownService ? "  🎥" : "  🔗" } ?? ""
        return "\(mark)\(time(m.start, timeZone: timeZone))   \(m.title.isEmpty ? strings.untitled : m.title)\(info)\(place)\(video)"
    }

    /// Second line of a running meeting in the dropdown, e.g. "12 min left · ends at 9:45".
    public static func menuDetail(_ m: Meeting, now: Date, isPast: Bool, strings: Strings,
                                  timeZone: TimeZone = .current) -> String? {
        guard !isPast, m.start <= now, m.end > now else { return nil }
        return strings.left(left(until: m.end, now: now)) + " · " + strings.endsAt(time(m.end, timeZone: timeZone))
    }

    /// Day header for the dropdown list.
    public static func dayHeader(_ date: Date, now: Date, strings: Strings, calendar: Calendar = .current) -> String {
        if calendar.isDate(date, inSameDayAs: now) { return strings.today }
        if let t = calendar.date(byAdding: .day, value: 1, to: now), calendar.isDate(date, inSameDayAs: t) { return strings.tomorrow }
        if let y = calendar.date(byAdding: .day, value: -1, to: now), calendar.isDate(date, inSameDayAs: y) { return strings.yesterday }
        return strings.later
    }
}
