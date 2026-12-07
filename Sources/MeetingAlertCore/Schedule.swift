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
