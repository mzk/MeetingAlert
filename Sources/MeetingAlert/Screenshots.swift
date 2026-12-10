#if canImport(AppKit)
import AppKit
import MeetingAlertCore

/// `MeetingAlert --render-screenshots <dir>` renders the README screenshots from the app's own views.
/// No calendar access or screen-recording permission needed, so it runs in CI as well.
@MainActor
enum Screenshots {
    static let timeZone = TimeZone(identifier: "Europe/Prague")!
    /// Monday 7 Dec 2026, 9:59:18 in Prague.
    static let referenceNow = ISO8601DateFormatter().date(from: "2026-12-07T08:59:18Z")!
    /// 10:02 the same day: the sprint planning started two minutes ago (menu preview).
    static let menuNow = ISO8601DateFormatter().date(from: "2026-12-07T09:02:00Z")!
    /// 10:25 the same day: the sprint planning is running and ends in 5 minutes.
    static let reminderNow = ISO8601DateFormatter().date(from: "2026-12-07T09:25:00Z")!

    static func demoMeetings(strings: Strings, start: Date) -> [Meeting] {
        [Meeting(id: "demo",
                 title: strings.demoTitle,
                 start: start,
                 end: start.addingTimeInterval(30 * 60),
                 location: strings.demoRoom,
                 url: URL(string: "https://meet.google.com/abc-defg-hij"),
                 calendarTitle: strings.lang == .cs ? "Práce" : "Work")]
    }

    /// A small day of meetings around `referenceNow` for the menu preview.
    static func demoDay(strings s: Strings) -> [Meeting] {
        let cs = s.lang == .cs
        func at(_ h: Int, _ m: Int, dayOffset: Int = 0) -> Date {
            var c = Calendar(identifier: .gregorian)
            c.timeZone = timeZone
            let day = c.date(byAdding: .day, value: dayOffset, to: referenceNow)!
            return c.date(bySettingHour: h, minute: m, second: 0, of: day)!
        }
        return [
            Meeting(id: "standup", title: cs ? "Denní standup" : "Daily standup",
                    start: at(9, 0), end: at(9, 15), location: cs ? "Zasedačka Vltava" : "Room Vltava"),
            Meeting(id: "planning", title: s.demoTitle, start: at(10, 0), end: at(10, 30),
                    location: s.demoRoom, url: URL(string: "https://meet.google.com/abc-defg-hij")),
            Meeting(id: "oneonone", title: cs ? "1:1 s Janou" : "1:1 with Jana", start: at(10, 30), end: at(11, 0),
                    location: "https://zoom.us/j/123456789"),
            Meeting(id: "review", title: cs ? "Review produktu" : "Product review", start: at(14, 0), end: at(15, 0),
                    location: cs ? "Zasedačka Labe" : "Room Labe"),
            Meeting(id: "retro", title: cs ? "Retrospektiva" : "Retrospective", start: at(9, 30, dayOffset: 1),
                    end: at(10, 30, dayOffset: 1), location: cs ? "Zasedačka Vltava" : "Room Vltava"),
        ]
    }

    static func render(to dir: URL) {
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        for lang in Language.allCases {
            let s = Strings(lang)
            write(renderAlert(strings: s), to: dir.appendingPathComponent("alert-\(lang.rawValue).png"))
            write(renderMenu(strings: s), to: dir.appendingPathComponent("menu-\(lang.rawValue).png"))
            write(renderReminder(strings: s), to: dir.appendingPathComponent("reminder-\(lang.rawValue).png"))
        }
        print("Screenshots written to \(dir.path)")
    }

    private static func write(_ data: Data?, to url: URL) {
        guard let data else { print("✗ could not render \(url.lastPathComponent)"); return }
        do { try data.write(to: url) } catch { print("✗ \(url.lastPathComponent): \(error)") }
    }

    // MARK: Alert

    static func renderAlert(strings: Strings) -> Data? {
        let size = NSSize(width: 1440, height: 900)
        let start = referenceNow.addingTimeInterval(42)
        let view = AlertView.build(meetings: demoMeetings(strings: strings, start: start),
                                   accent: AlertView.defaultAccent, size: size, strings: strings, timeZone: timeZone)
        view.apply(secondsUntilStart: 42, strings: strings)

        let window = NSWindow(contentRect: NSRect(origin: .zero, size: size), styleMask: [.borderless],
                              backing: .buffered, defer: false)
        window.appearance = NSAppearance(named: .darkAqua)
        window.contentView = view.root
        view.root.layoutSubtreeIfNeeded()

        let root = view.root
        guard let rep = root.bitmapImageRepForCachingDisplay(in: root.bounds) else { return nil }
        NSAppearance(named: .darkAqua)?.performAsCurrentDrawingAppearance {
            root.cacheDisplay(in: root.bounds, to: rep)
        }
        return rep.representation(using: .png, properties: [:])
    }

    // MARK: Menu bar + dropdown preview

    static func renderMenu(strings s: Strings) -> Data? {
        let meetings = demoDay(strings: s)
        let now = menuNow
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = timeZone

        enum Row { case header(String), item(String, detail: String?, past: Bool), separator, action(String) }
        var rows: [Row] = []
        let list: [(Meeting, Bool)] = (Schedule.previous(meetings, now: now).map { [($0, true)] } ?? [])
            + Schedule.upcoming(meetings, now: now).map { ($0, false) }
        var lastHeader = ""
        for (m, past) in list {
            let h = Format.dayHeader(m.start, now: now, strings: s, calendar: cal)
            if h != lastHeader {
                if !lastHeader.isEmpty { rows.append(.separator) }
                rows.append(.header(h))
                lastHeader = h
            }
            rows.append(.item(Format.menuLine(m, now: now, isPast: past, strings: s, timeZone: timeZone),
                              detail: Format.menuDetail(m, now: now, isPast: past, strings: s, timeZone: timeZone), past: past))
        }
        rows += [.separator, .action(s.calendars(active: 3, total: 4) + "   ▸"), .action(s.testAlert),
                 .action(s.alertBefore + "   ▸"), .action(s.remindBeforeEnd + "   ▸"), .action("✓ " + s.launchAtLogin), .action(s.refresh),
                 .separator, .action(s.quit + "        ⌘Q")]

        let rowH: CGFloat = 24, detailH: CGFloat = 17, sepH: CGFloat = 11, barH: CGFloat = 30
        let panelW: CGFloat = 520, width: CGFloat = 860
        let panelH = rows.reduce(CGFloat(12)) { acc, r in
            if case .separator = r { return acc + sepH }
            if case .item(_, let d?, _) = r, !d.isEmpty { return acc + rowH + detailH }
            return acc + rowH
        }
        let size = NSSize(width: width, height: barH + 8 + panelH + 24)
        let title = Format.menuBarTitle(current: Schedule.current(meetings, now: now), next: Schedule.next(meetings, now: now),
                                        now: now, strings: s, timeZone: timeZone)
        let clockText = Format.time(now, timeZone: timeZone)

        return png(size: size) {
            // Desktop background
            NSColor(srgbRed: 0.16, green: 0.20, blue: 0.30, alpha: 1).setFill()
            NSRect(origin: .zero, size: size).fill()
            // Menu bar
            NSColor(white: 0.12, alpha: 1).setFill()
            NSRect(x: 0, y: size.height - barH, width: size.width, height: barH).fill()
            let barFont = NSFont.systemFont(ofSize: 14, weight: .medium)
            let titleStr = NSAttributedString(string: title, attributes: [.font: barFont, .foregroundColor: NSColor.white])
            let tw = titleStr.size().width
            let titleX = size.width - 150 - tw
            NSColor(white: 1, alpha: 0.18).setFill()
            NSBezierPath(roundedRect: NSRect(x: titleX - 8, y: size.height - barH + 3, width: tw + 16, height: barH - 6),
                         xRadius: 5, yRadius: 5).fill()
            titleStr.draw(at: NSPoint(x: titleX, y: size.height - barH + (barH - titleStr.size().height) / 2))
            let clock = NSAttributedString(string: (s.lang == .cs ? "Po 7. 12.  " : "Mon Dec 7  ") + clockText, attributes: [.font: barFont, .foregroundColor: NSColor.white])
            clock.draw(at: NSPoint(x: size.width - 16 - clock.size().width, y: size.height - barH + (barH - clock.size().height) / 2))

            // Dropdown panel
            let px = max(12, titleX - 8)
            let panel = NSRect(x: px, y: size.height - barH - 6 - panelH, width: panelW, height: panelH)
            NSColor(white: 0.17, alpha: 0.98).setFill()
            NSBezierPath(roundedRect: panel, xRadius: 10, yRadius: 10).fill()
            NSColor(white: 1, alpha: 0.12).setStroke()
            NSBezierPath(roundedRect: panel, xRadius: 10, yRadius: 10).stroke()

            let font = NSFont.menuFont(ofSize: 14)
            var y = panel.maxY - 6
            for r in rows {
                switch r {
                case .separator:
                    y -= sepH
                    NSColor(white: 1, alpha: 0.12).setFill()
                    NSRect(x: panel.minX + 10, y: y + sepH / 2, width: panelW - 20, height: 1).fill()
                case .header(let t):
                    y -= rowH
                    NSAttributedString(string: t, attributes: [.font: NSFont.systemFont(ofSize: 12, weight: .semibold),
                                                               .foregroundColor: NSColor(white: 1, alpha: 0.45)])
                        .draw(at: NSPoint(x: panel.minX + 14, y: y + 5))
                case .item(let t, let detail, let past):
                    y -= rowH
                    NSAttributedString(string: t, attributes: [.font: font,
                                                               .foregroundColor: NSColor(white: 1, alpha: past ? 0.3 : 0.92)])
                        .draw(at: NSPoint(x: panel.minX + 14, y: y + 3))
                    if let detail {
                        y -= detailH
                        NSAttributedString(string: detail, attributes: [.font: NSFont.menuFont(ofSize: 12),
                                                                        .foregroundColor: NSColor(white: 1, alpha: 0.55)])
                            .draw(at: NSPoint(x: panel.minX + 14 + 18, y: y + 5))
                    }
                case .action(let t):
                    y -= rowH
                    NSAttributedString(string: t, attributes: [.font: font, .foregroundColor: NSColor(white: 1, alpha: 0.92)])
                        .draw(at: NSPoint(x: panel.minX + 14, y: y + 3))
                }
            }
        }
    }

    // MARK: Menu bar during a meeting + reminder before the end

    static func renderReminder(strings s: Strings) -> Data? {
        let meetings = demoDay(strings: s)
        let now = reminderNow
        let current = Schedule.current(meetings, now: now)
        let next = Schedule.next(meetings, now: now)
        let barTitle = Format.menuBarTitle(current: current, next: next, now: now, strings: s, timeZone: timeZone)
        guard let current else { return nil }
        let text = Format.endReminder(current, next: next, now: now, strings: s, timeZone: timeZone)

        let view = EndReminderView.build(headline: text.headline, title: text.title, next: text.next,
                                         accent: AlertView.defaultAccent)
        let holder = NSWindow(contentRect: view.frame, styleMask: [.borderless], backing: .buffered, defer: false)
        holder.appearance = NSAppearance(named: .darkAqua)
        holder.contentView = view
        view.layoutSubtreeIfNeeded()
        guard let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return nil }
        NSAppearance(named: .darkAqua)?.performAsCurrentDrawingAppearance { view.cacheDisplay(in: view.bounds, to: rep) }
        let panelImage = NSImage(size: view.bounds.size)
        panelImage.addRepresentation(rep)

        let barH: CGFloat = 30, width: CGFloat = 860
        let size = NSSize(width: width, height: barH + 12 + view.bounds.height + 24)
        return png(size: size) {
            NSColor(srgbRed: 0.16, green: 0.20, blue: 0.30, alpha: 1).setFill()
            NSRect(origin: .zero, size: size).fill()
            NSColor(white: 0.12, alpha: 1).setFill()
            NSRect(x: 0, y: size.height - barH, width: size.width, height: barH).fill()

            let barFont = NSFont.systemFont(ofSize: 14, weight: .medium)
            let clock = NSAttributedString(string: s.lang == .cs ? "Po 7. 12.  10:25" : "Mon Dec 7  10:25",
                                           attributes: [.font: barFont, .foregroundColor: NSColor.white])
            clock.draw(at: NSPoint(x: size.width - 16 - clock.size().width, y: size.height - barH + (barH - clock.size().height) / 2))

            let title = NSAttributedString(string: barTitle, attributes: [.font: barFont, .foregroundColor: NSColor.white])
            let titleX = size.width - 170 - title.size().width
            title.draw(at: NSPoint(x: titleX, y: size.height - barH + (barH - title.size().height) / 2))

            let pw = view.bounds.width, ph = view.bounds.height
            panelImage.draw(in: NSRect(x: size.width - pw - 16, y: size.height - barH - 12 - ph, width: pw, height: ph))
        }
    }

    static func png(size: NSSize, scale: CGFloat = 2, draw: () -> Void) -> Data? {
        guard let rep = NSBitmapImageRep(bitmapDataPlanes: nil,
                                         pixelsWide: Int(size.width * scale), pixelsHigh: Int(size.height * scale),
                                         bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                         colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0) else { return nil }
        rep.size = size
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
        draw()
        NSGraphicsContext.restoreGraphicsState()
        return rep.representation(using: .png, properties: [:])
    }
}
#endif
