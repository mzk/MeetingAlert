import Foundation

/// Decides which meetings to show and when to fire the full-screen alert.
public enum Schedule {
    /// How long after the start an alert may still fire (e.g. the Mac just woke up).
    public static let defaultGrace: TimeInterval = 180

    /// Relevant meetings that have not ended yet, sorted by start.
    public static func upcoming(_ meetings: [Meeting], now: Date) -> [Meeting] {
        meetings
            .filter { $0.isRelevant && $0.end > now }
            .sorted { ($0.start, $0.title) < ($1.start, $1.title) }
    }

    /// The most recent relevant meeting that has already ended (within `lookback`).
    public static func previous(_ meetings: [Meeting], now: Date, lookback: TimeInterval = 24 * 3600) -> Meeting? {
        meetings
            .filter { $0.isRelevant && $0.end <= now && $0.end > now.addingTimeInterval(-lookback) }
            .max { $0.end < $1.end }
    }

    /// The next meeting that has not started yet, within `horizon`.
    public static func next(_ meetings: [Meeting], now: Date, horizon: TimeInterval = 12 * 3600) -> Meeting? {
        upcoming(meetings, now: now).first {
            $0.start > now && $0.start.timeIntervalSince(now) < horizon
        }
    }

    /// The running meeting that ends first (the one whose remaining time matters most).
    public static func current(_ meetings: [Meeting], now: Date) -> Meeting? {
        meetings
            .filter { $0.isRelevant && $0.start <= now && $0.end > now }
            .min { ($0.end, $0.start, $0.title) < ($1.end, $1.start, $1.title) }
    }

    /// How long after the end a reminder set to 0 min ("at the end") may still fire.
    public static let endGrace: TimeInterval = 60

    /// Started meetings that end within `lead` seconds and have not been reminded yet. A negative
    /// `lead` turns the reminder off; 0 reminds at the end (up to `endGrace` after it). Meetings no
    /// longer than `lead` are skipped: the reminder would arrive together with the start alert.
    public static func endingSoon(_ meetings: [Meeting],
                                  now: Date,
                                  lead: TimeInterval,
                                  alreadyReminded: Set<String>) -> [Meeting] {
        guard lead >= 0 else { return [] }
        let latest = lead > 0 ? 0 : -endGrace
        return meetings
            .filter { m in
                let left = m.end.timeIntervalSince(now)
                return m.isRelevant && m.start <= now && left > latest && left <= lead
                    && m.end.timeIntervalSince(m.start) > lead
                    && !alreadyReminded.contains(m.occurrenceKey)
            }
            .sorted { ($0.end, $0.title) < ($1.end, $1.title) }
    }

    /// Meetings whose alert should fire now: starting within `lead` seconds (or started less than
    /// `grace` seconds ago) and not alerted yet.
    public static func due(_ meetings: [Meeting],
                           now: Date,
                           lead: TimeInterval,
                           alreadyAlerted: Set<String>,
                           grace: TimeInterval = defaultGrace) -> [Meeting] {
        upcoming(meetings, now: now).filter { m in
            let dt = m.start.timeIntervalSince(now)
            return dt <= lead && dt > -grace && !alreadyAlerted.contains(m.occurrenceKey)
        }
    }
}
