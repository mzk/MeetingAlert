import Foundation

/// A calendar event reduced to what MeetingAlert needs. Independent of EventKit so it can be tested.
public struct Meeting: Equatable, Hashable {
    public var id: String
    public var title: String
    public var start: Date
    public var end: Date
    public var location: String?
    public var notes: String?
    public var url: URL?
    public var calendarTitle: String?
    public var isAllDay: Bool
    public var isCanceled: Bool
    public var isDeclined: Bool

    public init(id: String,
                title: String,
                start: Date,
                end: Date,
                location: String? = nil,
                notes: String? = nil,
                url: URL? = nil,
                calendarTitle: String? = nil,
                isAllDay: Bool = false,
                isCanceled: Bool = false,
                isDeclined: Bool = false) {
        self.id = id
        self.title = title
        self.start = start
        self.end = end
        self.location = location
        self.notes = notes
        self.url = url
        self.calendarTitle = calendarTitle
        self.isAllDay = isAllDay
        self.isCanceled = isCanceled
        self.isDeclined = isDeclined
    }

    /// Unique per occurrence (recurring events share `id`).
    public var occurrenceKey: String { "\(id)|\(start.timeIntervalSince1970)" }

    /// Whether the meeting should be shown / alerted at all.
    public var isRelevant: Bool { !isAllDay && !isCanceled && !isDeclined }

    /// Online meeting link, if any (see `JoinLink.isKnownService`).
    public var joinLink: JoinLink? { LinkFinder.find(url: url, location: location, notes: notes) }

    public var joinURL: URL? { joinLink?.url }

    /// Physical place (meeting room), if the location is not just a link.
    public var place: String? { LinkFinder.placeText(location) }
}
