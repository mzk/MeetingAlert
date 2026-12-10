#if canImport(AppKit)
import AppKit
import EventKit
import ServiceManagement
import MeetingAlertCore

// MARK: - Calendar access (EventKit = calendars from the Calendar app / Internet Accounts)

final class CalendarService {
    let store = EKEventStore()

    var authorized: Bool {
        let s = EKEventStore.authorizationStatus(for: .event)
        if #available(macOS 14.0, *) { return s == .fullAccess }
        return s.rawValue == 3 // .authorized
    }

    /// Calendars switched off in the menu (stored as calendarIdentifier).
    var disabledIDs: Set<String> {
        get { Set(UserDefaults.standard.stringArray(forKey: "disabledCalendars") ?? []) }
        set { UserDefaults.standard.set(Array(newValue), forKey: "disabledCalendars") }
    }

    var allCalendars: [EKCalendar] {
        guard authorized else { return [] }
        return store.calendars(for: .event).sorted {
            ($0.source?.title ?? "", $0.title) < ($1.source?.title ?? "", $1.title)
        }
    }

    var activeCalendars: [EKCalendar] {
        let off = disabledIDs
        return allCalendars.filter { !off.contains($0.calendarIdentifier) }
    }

    func requestAccess(_ done: @escaping @MainActor (Bool) -> Void) {
        if #available(macOS 14.0, *) {
            store.requestFullAccessToEvents { ok, _ in Task { @MainActor in done(ok) } }
        } else {
            store.requestAccess(to: .event) { ok, _ in Task { @MainActor in done(ok) } }
        }
    }

    /// Meetings from 24 h ago to `hours` ahead, plus calendar colors keyed by meeting id.
    func fetch(hours: Double = 36) -> (meetings: [Meeting], colors: [String: NSColor]) {
        let cals = activeCalendars
        guard !cals.isEmpty else { return ([], [:]) }
        let now = Date()
        let pred = store.predicateForEvents(withStart: now.addingTimeInterval(-24 * 3600),
                                            end: now.addingTimeInterval(hours * 3600),
                                            calendars: cals)
        var colors: [String: NSColor] = [:]
        let meetings = store.events(matching: pred).map { e -> Meeting in
            let m = Self.meeting(from: e)
            if let c = e.calendar?.color { colors[m.id] = c }
            return m
        }
        return (meetings, colors)
    }

    static func meeting(from e: EKEvent) -> Meeting {
        Meeting(id: e.calendarItemIdentifier,
                title: e.title ?? "",
                start: e.startDate,
                end: e.endDate,
                location: e.location,
                notes: e.notes,
                url: e.url,
                calendarTitle: e.calendar?.title,
                isAllDay: e.isAllDay,
                isCanceled: e.status == .canceled,
                isDeclined: e.attendees?.first(where: { $0.isCurrentUser })?.participantStatus == .declined)
    }
}

// MARK: - Full-screen alert view

/// Solid (optionally rounded) fill drawn in draw(_:) so it also appears in rendered screenshots.
class FillView: NSView {
    let color: NSColor
    let radius: CGFloat
    init(color: NSColor, radius: CGFloat = 0) {
        self.color = color
        self.radius = radius
        super.init(frame: .zero)
    }
    required init?(coder: NSCoder) { fatalError("not used") }
    override func draw(_ dirtyRect: NSRect) {
        color.setFill()
        NSBezierPath(roundedRect: bounds, xRadius: radius, yRadius: radius).fill()
    }
}

@MainActor
struct AlertView {
    let root: NSView
    let head: NSTextField
    let countdown: NSTextField

    static let defaultAccent = NSColor(srgbRed: 0.26, green: 0.52, blue: 0.96, alpha: 1)

    private static func label(_ s: String, size: CGFloat, weight: NSFont.Weight = .regular,
                              color: NSColor = .white, mono: Bool = false, maxWidth: CGFloat, lines: Int = 1) -> NSTextField {
        let l = NSTextField(labelWithString: s)
        l.font = mono ? .monospacedDigitSystemFont(ofSize: size, weight: weight) : .systemFont(ofSize: size, weight: weight)
        l.textColor = color
        l.alignment = .center
        l.lineBreakMode = lines == 1 ? .byTruncatingTail : .byWordWrapping
        l.maximumNumberOfLines = lines
        l.preferredMaxLayoutWidth = maxWidth
        l.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return l
    }

    static func build(meetings: [Meeting], accent: NSColor, size: NSSize, strings: Strings,
                      timeZone: TimeZone = .current,
                      target: AnyObject? = nil, join: Selector? = nil, dismiss: Selector? = nil) -> AlertView {
        let ev = meetings[0]
        let others = meetings.dropFirst()
        let maxW = size.width * 0.8
        let dim = NSColor(white: 1, alpha: 0.7)

        let root = FillView(color: NSColor(calibratedWhite: 0.05, alpha: 0.94))
        root.frame = NSRect(origin: .zero, size: size)
        root.appearance = NSAppearance(named: .darkAqua)

        let bar = FillView(color: accent, radius: 4)
        bar.translatesAutoresizingMaskIntoConstraints = false
        bar.widthAnchor.constraint(equalToConstant: 140).isActive = true
        bar.heightAnchor.constraint(equalToConstant: 8).isActive = true

        let head = label(strings.startsIn, size: 24, weight: .semibold, color: dim, maxWidth: maxW)
        let countdown = label("", size: 170, weight: .bold, mono: true, maxWidth: maxW)
        let title = label(ev.title.isEmpty ? strings.untitled : ev.title, size: 64, weight: .bold, maxWidth: maxW, lines: 2)

        var meta = "\(Format.time(ev.start, timeZone: timeZone)) – \(Format.time(ev.end, timeZone: timeZone)) (\(Format.length(ev)))"
        if let c = ev.calendarTitle { meta += "   ·   \(c)" }
        let time = label(meta, size: 26, color: dim, maxWidth: maxW)

        var views: [NSView] = [bar, head, countdown, title, time]
        if let place = ev.place {
            views.append(label("📍 " + place, size: 36, weight: .medium, maxWidth: maxW, lines: 2))
        }
        let link = ev.joinLink
        if let l = link {
            views.append(label(Format.linkText(l), size: 30, weight: .medium, color: dim, maxWidth: maxW))
        }
        if !others.isEmpty {
            let names = others.map { $0.title.isEmpty ? strings.untitled : $0.title }.joined(separator: ", ")
            views.append(label(strings.alsoNow + names, size: 22, color: dim, maxWidth: maxW, lines: 2))
        }

        let buttons = NSStackView()
        buttons.orientation = .horizontal
        buttons.spacing = 24
        if let l = link {
            // Enter joins only recognised meeting services. Any other link (it comes from the
            // invite, which anyone can send) needs a deliberate click and shows its domain.
            let buttonTitle = l.isKnownService ? strings.join : strings.openLink(l.label)
            let b = NSButton(title: "  \(buttonTitle)  ", target: target, action: join)
            if l.isKnownService { b.keyEquivalent = "\r" }
            b.controlSize = .large
            b.font = .systemFont(ofSize: 20, weight: .semibold)
            buttons.addArrangedSubview(b)
        }
        let d = NSButton(title: "  \(strings.dismiss)  ", target: target, action: dismiss)
        d.keyEquivalent = "\u{1b}"
        d.controlSize = .large
        d.font = .systemFont(ofSize: 20, weight: .medium)
        buttons.addArrangedSubview(d)
        views.append(buttons)

        let stack = NSStackView(views: views)
        stack.orientation = .vertical
        stack.alignment = .centerX
        stack.spacing = 18
        stack.setCustomSpacing(36, after: time)
        if let prev = views.dropLast().last { stack.setCustomSpacing(48, after: prev) }
        stack.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: root.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: root.centerYAnchor),
            stack.widthAnchor.constraint(lessThanOrEqualTo: root.widthAnchor, multiplier: 0.85),
        ])
        return AlertView(root: root, head: head, countdown: countdown)
    }

    func apply(secondsUntilStart dt: TimeInterval, strings: Strings) {
        let c = Format.countdown(secondsUntilStart: dt)
        countdown.stringValue = c.text
        countdown.textColor = c.started ? .systemRed : .white
        head.stringValue = c.started ? strings.startedAgo : strings.startsIn
    }
}

// MARK: - Full-screen alert controller

final class KeyWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

@MainActor
final class AlertController: NSObject {
    private var windows: [NSWindow] = []
    private var views: [AlertView] = []
    private var timer: Timer?
    private var primary: Meeting?
    private var shown: [Meeting] = []
    private var accent: NSColor = AlertView.defaultAccent
    private var playedStartSound = false
    private let strings: Strings

    var isShowing: Bool { !windows.isEmpty }

    init(strings: Strings) {
        self.strings = strings
        super.init()
        // A monitor unplugged (or plugged in, or its resolution changed) while an alert is up:
        // macOS would move the orphaned window onto a remaining screen, stacking two alerts there.
        NotificationCenter.default.addObserver(self, selector: #selector(screensChanged),
                                               name: NSApplication.didChangeScreenParametersNotification, object: nil)
    }

    func show(meetings: [Meeting], accent: NSColor) {
        close()
        guard let ev = meetings.first else { return }
        primary = ev
        shown = meetings
        self.accent = accent
        playedStartSound = false

        buildWindows()
        NSSound(named: "Glass")?.play()

        update()
        let t = Timer(timeInterval: 0.5, target: self, selector: #selector(update), userInfo: nil, repeats: true)
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    /// One window per current screen; replaces any windows already shown.
    private func buildWindows() {
        removeWindows()
        for screen in NSScreen.screens {
            let w = KeyWindow(contentRect: screen.frame, styleMask: [.borderless], backing: .buffered, defer: false)
            w.setFrame(screen.frame, display: false)
            w.level = .screenSaver
            w.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
            w.isOpaque = false
            w.backgroundColor = .clear
            w.hasShadow = false
            w.isReleasedWhenClosed = false
            let v = AlertView.build(meetings: shown, accent: accent, size: screen.frame.size, strings: strings,
                                    target: self, join: #selector(joinMeeting), dismiss: #selector(dismissAlert))
            w.contentView = v.root
            w.orderFrontRegardless()
            windows.append(w)
            views.append(v)
        }
        NSApp.activate(ignoringOtherApps: true)
        (windows.first(where: { $0.screen == NSScreen.main }) ?? windows.first)?.makeKeyAndOrderFront(nil)
    }

    private func removeWindows() {
        windows.forEach { $0.orderOut(nil) }
        windows.removeAll()
        views.removeAll()
    }

    @objc private func screensChanged() {
        guard primary != nil else { return }
        buildWindows()
        update()
    }

    func close() {
        timer?.invalidate()
        timer = nil
        removeWindows()
        primary = nil
        shown = []
    }

    @objc private func update() {
        guard let ev = primary else { return }
        let dt = ev.start.timeIntervalSinceNow
        views.forEach { $0.apply(secondsUntilStart: dt, strings: strings) }
        if dt <= 0 && !playedStartSound {
            playedStartSound = true
            NSSound(named: "Glass")?.play()
        }
        if dt < -15 * 60 { close() }
    }

    @objc private func joinMeeting() {
        if let l = primary?.joinURL { NSWorkspace.shared.open(l) }
        close()
    }

    @objc private func dismissAlert() { close() }
}

// MARK: - Reminder before a meeting ends (small, top-right, never takes focus)

/// Rounded background that closes the reminder when clicked.
final class ReminderBackground: FillView {
    var onClick: (() -> Void)?
    override func mouseDown(with event: NSEvent) { onClick?() }
}

@MainActor
enum EndReminderView {
    static let width: CGFloat = 340

    static func build(headline: String, title: String, next: String?, accent: NSColor) -> ReminderBackground {
        let root = ReminderBackground(color: NSColor(calibratedWhite: 0.12, alpha: 0.96), radius: 12)
        root.appearance = NSAppearance(named: .darkAqua)
        root.translatesAutoresizingMaskIntoConstraints = false

        let bar = FillView(color: accent, radius: 2)
        bar.translatesAutoresizingMaskIntoConstraints = false

        func label(_ s: String, size: CGFloat, weight: NSFont.Weight, color: NSColor, lines: Int) -> NSTextField {
            let l = NSTextField(labelWithString: s)
            l.font = .systemFont(ofSize: size, weight: weight)
            l.textColor = color
            l.lineBreakMode = lines == 1 ? .byTruncatingTail : .byWordWrapping
            l.maximumNumberOfLines = lines
            l.preferredMaxLayoutWidth = width - 44
            l.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
            return l
        }
        var views: [NSView] = [
            label(headline, size: 13, weight: .semibold, color: .systemOrange, lines: 1),
            label(title, size: 16, weight: .bold, color: .white, lines: 2),
        ]
        if let next { views.append(label(next, size: 12, weight: .regular, color: NSColor(white: 1, alpha: 0.7), lines: 2)) }

        let stack = NSStackView(views: views)
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 4
        stack.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(bar)
        root.addSubview(stack)
        NSLayoutConstraint.activate([
            root.widthAnchor.constraint(equalToConstant: width),
            bar.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 12),
            bar.topAnchor.constraint(equalTo: stack.topAnchor, constant: 2),
            bar.bottomAnchor.constraint(equalTo: stack.bottomAnchor, constant: -2),
            bar.widthAnchor.constraint(equalToConstant: 4),
            stack.leadingAnchor.constraint(equalTo: bar.trailingAnchor, constant: 12),
            stack.trailingAnchor.constraint(lessThanOrEqualTo: root.trailingAnchor, constant: -16),
            stack.topAnchor.constraint(equalTo: root.topAnchor, constant: 12),
            stack.bottomAnchor.constraint(equalTo: root.bottomAnchor, constant: -12),
        ])
        root.layoutSubtreeIfNeeded()
        root.frame = NSRect(origin: .zero, size: root.fittingSize)
        return root
    }
}

@MainActor
final class EndReminderController: NSObject {
    private var panel: NSPanel?
    private var timer: Timer?

    func show(_ m: Meeting, next: Meeting?, accent: NSColor, strings: Strings) {
        close()
        let text = Format.endReminder(m, next: next, now: Date(), strings: strings)
        let view = EndReminderView.build(headline: text.headline, title: text.title, next: text.next, accent: accent)
        view.onClick = { [weak self] in self?.close() }
        guard let screen = NSScreen.main ?? NSScreen.screens.first else { return }
        let vf = screen.visibleFrame
        let size = view.frame.size
        let p = NSPanel(contentRect: NSRect(x: vf.maxX - size.width - 16, y: vf.maxY - size.height - 12,
                                            width: size.width, height: size.height),
                        styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        p.level = .statusBar
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        p.isOpaque = false
        p.backgroundColor = .clear
        p.hasShadow = true
        p.hidesOnDeactivate = false
        p.isReleasedWhenClosed = false
        p.contentView = view
        p.orderFrontRegardless()
        panel = p
        NSSound(named: "Tink")?.play()

        let t = Timer(timeInterval: 12, target: self, selector: #selector(timeout), userInfo: nil, repeats: false)
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    @objc private func timeout() { close() }

    func close() {
        timer?.invalidate()
        timer = nil
        panel?.orderOut(nil)
        panel = nil
    }
}

// MARK: - Menu item for a running meeting

@MainActor
enum RunningMenuItem {
    /// The meeting line, then a smaller grey line with the time left.
    static func title(_ line: String, detail: String, color: NSColor = .labelColor,
                      detailColor: NSColor = .secondaryLabelColor) -> NSAttributedString {
        let font = NSFont.menuFont(ofSize: 0)
        let s = NSMutableAttributedString(string: line, attributes: [.font: font, .foregroundColor: color])
        s.append(NSAttributedString(string: "\n" + detail, attributes: [
            .font: NSFont.menuFont(ofSize: font.pointSize - 2), .foregroundColor: detailColor,
        ]))
        return s
    }
}

// MARK: - Menu bar app

@main
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    static var instance: AppDelegate?

    static func main() {
        let args = CommandLine.arguments
        if let i = args.firstIndex(of: "--render-screenshots") {
            let dir = i + 1 < args.count ? args[i + 1] : "docs/screenshots"
            _ = NSApplication.shared
            Screenshots.render(to: URL(fileURLWithPath: dir))
            return
        }
        let app = NSApplication.shared
        let d = AppDelegate()
        instance = d
        app.delegate = d
        app.setActivationPolicy(.accessory)
        app.run()
    }

    let strings = Strings()
    let cal = CalendarService()
    lazy var alert = AlertController(strings: strings)
    let endReminder = EndReminderController()
    var statusItem: NSStatusItem!
    var meetings: [Meeting] = []
    var colors: [String: NSColor] = [:]
    var alerted = Set<String>()
    var remindedEnd = Set<String>()
    var lastTitle = ""
    var ticks = 0
    var availableUpdate: ReleaseInfo?

    static let aboutURL = URL(string: "https://oldasalek.cz/reference-meetingalert.html")!

    var currentVersion: Version {
        Version(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0") ?? Version("0")!
    }

    var checkUpdatesDaily: Bool {
        get { (UserDefaults.standard.object(forKey: "checkUpdatesDaily") as? Bool) ?? true }
        set { UserDefaults.standard.set(newValue, forKey: "checkUpdatesDaily") }
    }

    var leadSeconds: Double {
        get { (UserDefaults.standard.object(forKey: "leadSeconds") as? Double) ?? 60 }
        set { UserDefaults.standard.set(newValue, forKey: "leadSeconds") }
    }

    /// How long before a meeting ends to show the small reminder; 0 = at the end, negative = off.
    var endLeadSeconds: Double {
        get { (UserDefaults.standard.object(forKey: "endLeadSeconds") as? Double) ?? 300 }
        set { UserDefaults.standard.set(newValue, forKey: "endLeadSeconds") }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.title = "📅"
        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu

        NotificationCenter.default.addObserver(self, selector: #selector(storeChanged(_:)),
                                               name: .EKEventStoreChanged, object: cal.store)
        NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(storeChanged(_:)),
                                                          name: NSWorkspace.didWakeNotification, object: nil)

        let t = Timer(timeInterval: 5, target: self, selector: #selector(tick), userInfo: nil, repeats: true)
        RunLoop.main.add(t, forMode: .common)

        cal.requestAccess { [weak self] _ in self?.reload() }
        reload()
    }

    @objc nonisolated func storeChanged(_ n: Notification) {
        Task { @MainActor [weak self] in self?.reload() }
    }

    func reload() {
        (meetings, colors) = cal.fetch()
        tick()
    }

    @objc func tick() {
        ticks += 1
        if ticks % 12 == 0 { (meetings, colors) = cal.fetch() }       // every minute
        if ticks % 60 == 0 { cal.store.refreshSourcesIfNecessary() }  // every 5 minutes
        if ticks % 720 == 1 { checkForUpdatesIfDue() }                 // at launch, then hourly (checks once a day)

        let due = Schedule.due(meetings, now: Date(), lead: leadSeconds, alreadyAlerted: alerted)
        if let first = due.first {
            due.forEach { alerted.insert($0.occurrenceKey) }
            alert.show(meetings: due, accent: colors[first.id] ?? AlertView.defaultAccent)
        }
        let now = Date()
        let ending = Schedule.endingSoon(meetings, now: now, lead: endLeadSeconds, alreadyReminded: remindedEnd)
        if let first = ending.first {
            ending.forEach { remindedEnd.insert($0.occurrenceKey) }
            endReminder.show(first, next: Schedule.next(meetings, now: now),
                             accent: colors[first.id] ?? AlertView.defaultAccent, strings: strings)
        }
        updateTitle()
    }

    /// The text only changes once a minute; the button is touched only when it does.
    func updateTitle() {
        var title = "📅⚠️"
        if cal.authorized {
            let now = Date()
            title = Format.menuBarTitle(current: Schedule.current(meetings, now: now),
                                        next: Schedule.next(meetings, now: now), now: now, strings: strings)
        }
        guard title != lastTitle else { return }
        lastTitle = title
        statusItem.button?.title = title
    }

    // MARK: Menu

    @discardableResult
    private func add(_ menu: NSMenu, _ title: String, _ action: Selector?, key: String = "") -> NSMenuItem {
        let i = NSMenuItem(title: title, action: action, keyEquivalent: key)
        i.target = self
        menu.addItem(i)
        return i
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        if let u = availableUpdate {
            add(menu, strings.updateAvailableMenu(u.tag), #selector(showAvailableUpdate))
            menu.addItem(.separator())
        }
        (meetings, colors) = cal.fetch()
        let now = Date()

        if !cal.authorized {
            add(menu, strings.noAccess, nil)
            add(menu, strings.openPrivacy, #selector(openPrivacy))
            add(menu, strings.requestAccess, #selector(requestAgain))
        } else if cal.allCalendars.isEmpty {
            add(menu, strings.noCalendars, nil)
            add(menu, strings.addAccount, #selector(openAccounts))
        } else if cal.activeCalendars.isEmpty {
            add(menu, strings.noneSelected, nil)
        } else {
            let upcoming = Schedule.upcoming(meetings, now: now)
            let previous = Schedule.previous(meetings, now: now)
            let list: [(Meeting, Bool)] = (previous.map { [($0, true)] } ?? []) + upcoming.prefix(15).map { ($0, false) }
            var lastHeader = ""
            for (m, isPast) in list {
                let header = Format.dayHeader(m.start, now: now, strings: strings)
                if header != lastHeader {
                    if !lastHeader.isEmpty { menu.addItem(.separator()) }
                    add(menu, header, nil)
                    lastHeader = header
                }
                let text = Format.menuLine(m, now: now, isPast: isPast, strings: strings)
                if isPast {
                    // Previous meeting: grey and inactive.
                    let item = add(menu, text, nil)
                    item.isEnabled = false
                    item.attributedTitle = NSAttributedString(string: text, attributes: [
                        .foregroundColor: NSColor.tertiaryLabelColor,
                        .font: NSFont.menuFont(ofSize: 0),
                    ])
                } else {
                    let item = add(menu, text, #selector(openEvent(_:)))
                    if let detail = Format.menuDetail(m, now: now, isPast: false, strings: strings) {
                        item.attributedTitle = RunningMenuItem.title(text, detail: detail)
                    }
                    item.representedObject = m.joinURL
                    item.toolTip = [m.place, m.calendarTitle].compactMap { $0 }.joined(separator: " · ")
                }
            }
            if upcoming.isEmpty { add(menu, strings.noUpcoming, nil) }
        }

        menu.addItem(.separator())
        let all = cal.allCalendars
        if !all.isEmpty {
            let calItem = NSMenuItem(title: strings.calendars(active: cal.activeCalendars.count, total: all.count),
                                     action: nil, keyEquivalent: "")
            let sub = NSMenu()
            add(sub, strings.enableAll, #selector(enableAllCalendars))
            add(sub, strings.disableAll, #selector(disableAllCalendars))
            var lastSource = ""
            for c in all {
                let src = c.source?.title ?? strings.other
                if src != lastSource {
                    sub.addItem(.separator())
                    add(sub, src, nil)
                    lastSource = src
                }
                sub.addItem(calendarItem(c))
            }
            calItem.submenu = sub
            menu.addItem(calItem)
        }

        add(menu, strings.testAlert, #selector(testAlert))

        let leadItem = NSMenuItem(title: strings.alertBefore, action: nil, keyEquivalent: "")
        let leadMenu = NSMenu()
        for (title, secs) in [("30 s", 30.0), ("1 min", 60.0), ("2 min", 120.0), ("5 min", 300.0)] {
            let i = add(leadMenu, title, #selector(setLead(_:)))
            i.tag = Int(secs)
            i.state = leadSeconds == secs ? .on : .off
        }
        leadItem.submenu = leadMenu
        menu.addItem(leadItem)

        let endItem = NSMenuItem(title: strings.remindBeforeEnd, action: nil, keyEquivalent: "")
        let endMenu = NSMenu()
        for (title, secs) in [(strings.off, -1.0), (strings.atTheEnd, 0.0), ("1 min", 60.0), ("2 min", 120.0), ("5 min", 300.0), ("10 min", 600.0)] {
            let i = add(endMenu, title, #selector(setEndLead(_:)))
            i.tag = Int(secs)
            i.state = endLeadSeconds == secs ? .on : .off
        }
        endMenu.addItem(.separator())
        add(endMenu, strings.tryIt, #selector(testEndReminder))
        endItem.submenu = endMenu
        menu.addItem(endItem)

        let login = add(menu, strings.launchAtLogin, #selector(toggleLogin))
        login.state = SMAppService.mainApp.status == .enabled ? .on : .off

        add(menu, strings.refresh, #selector(refreshNow))
        menu.addItem(.separator())
        add(menu, "\(strings.about) (\(strings.version(currentVersion.description)))", #selector(openAbout))
        add(menu, strings.checkNow, #selector(checkForUpdatesNow))
        let daily = add(menu, strings.checkDaily, #selector(toggleDailyUpdateCheck))
        daily.state = checkUpdatesDaily ? .on : .off
        menu.addItem(.separator())
        add(menu, strings.quit, #selector(quit), key: "q")
    }

    /// Checkbox item rendered as a view, so clicking it does not close the menu.
    private func calendarItem(_ c: EKCalendar) -> NSMenuItem {
        let item = NSMenuItem()
        let font = NSFont.menuFont(ofSize: 0)
        let title = NSMutableAttributedString(string: "● ", attributes: [.foregroundColor: c.color ?? NSColor.systemBlue, .font: font])
        title.append(NSAttributedString(string: c.title, attributes: [.foregroundColor: NSColor.labelColor, .font: font]))

        let cb = NSButton(checkboxWithTitle: c.title, target: self, action: #selector(toggleCalendar(_:)))
        cb.attributedTitle = title
        cb.state = cal.disabledIDs.contains(c.calendarIdentifier) ? .off : .on
        cb.identifier = NSUserInterfaceItemIdentifier(c.calendarIdentifier)
        cb.sizeToFit()

        let h: CGFloat = 24
        let v = NSView(frame: NSRect(x: 0, y: 0, width: max(240, cb.frame.width + 36), height: h))
        cb.setFrameOrigin(NSPoint(x: 16, y: (h - cb.frame.height) / 2))
        v.addSubview(cb)
        item.view = v
        return item
    }

    @objc func toggleCalendar(_ sender: NSButton) {
        guard let id = sender.identifier?.rawValue else { return }
        var off = cal.disabledIDs
        if sender.state == .on { off.remove(id) } else { off.insert(id) }
        cal.disabledIDs = off
        reload()
    }

    @objc func enableAllCalendars() {
        cal.disabledIDs = []
        reload()
    }

    @objc func disableAllCalendars() {
        cal.disabledIDs = Set(cal.allCalendars.map { $0.calendarIdentifier })
        reload()
    }

    @objc func openEvent(_ sender: NSMenuItem) {
        if let url = sender.representedObject as? URL {
            NSWorkspace.shared.open(url)
        } else {
            NSWorkspace.shared.open(URL(fileURLWithPath: "/System/Applications/Calendar.app"))
        }
    }

    @objc func testAlert() {
        let m = Screenshots.demoMeetings(strings: strings, start: Date().addingTimeInterval(leadSeconds))[0]
        alert.show(meetings: [m], accent: AlertView.defaultAccent)
    }

    @objc func setLead(_ sender: NSMenuItem) { leadSeconds = Double(sender.tag) }

    @objc func setEndLead(_ sender: NSMenuItem) { endLeadSeconds = Double(sender.tag) }

    @objc func testEndReminder() {
        let left = endLeadSeconds >= 0 ? endLeadSeconds : 300
        let m = Screenshots.demoMeetings(strings: strings, start: Date().addingTimeInterval(left - 30 * 60))[0]
        endReminder.show(m, next: nil, accent: AlertView.defaultAccent, strings: strings)
    }

    @objc func toggleLogin() {
        do {
            if SMAppService.mainApp.status == .enabled {
                try SMAppService.mainApp.unregister()
            } else {
                try SMAppService.mainApp.register()
            }
        } catch {
            let a = NSAlert()
            a.messageText = strings.loginFailed
            a.informativeText = "\(error.localizedDescription)\n\n\(strings.loginFailedHint)"
            NSApp.activate(ignoringOtherApps: true)
            a.runModal()
        }
    }

    @objc func refreshNow() {
        cal.store.refreshSourcesIfNecessary()
        reload()
    }

    @objc func requestAgain() {
        cal.requestAccess { [weak self] ok in
            if !ok { self?.openPrivacy() }
            self?.reload()
        }
    }

    @objc func openPrivacy() {
        if let u = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Calendars") {
            NSWorkspace.shared.open(u)
        }
    }

    @objc func openAccounts() {
        if let u = URL(string: "x-apple.systempreferences:com.apple.Internet-Accounts-Settings.extension") {
            NSWorkspace.shared.open(u)
        }
    }

    @objc func quit() { NSApp.terminate(nil) }

    // MARK: About & updates

    @objc func openAbout() { NSWorkspace.shared.open(Self.aboutURL) }

    @objc func toggleDailyUpdateCheck() {
        checkUpdatesDaily.toggle()
        if checkUpdatesDaily { checkForUpdatesIfDue() }
    }

    @objc func checkForUpdatesNow() { checkForUpdates(userInitiated: true) }

    @objc func showAvailableUpdate() {
        if let u = availableUpdate { showUpdateAlert(u) }
    }

    func checkForUpdatesIfDue() {
        let last = UserDefaults.standard.object(forKey: "lastUpdateCheck") as? Date
        guard checkUpdatesDaily, UpdateCheck.isDue(lastCheck: last, now: Date()) else { return }
        checkForUpdates(userInitiated: false)
    }

    /// One anonymous GET to the GitHub API. Nothing about the user or their calendars is sent.
    func checkForUpdates(userInitiated: Bool) {
        var req = URLRequest(url: UpdateCheck.latestReleaseAPI, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 20)
        req.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        req.setValue("MeetingAlert/\(currentVersion)", forHTTPHeaderField: "User-Agent")
        URLSession.shared.dataTask(with: req) { [weak self] data, response, _ in
            let status = (response as? HTTPURLResponse)?.statusCode ?? 0
            let release = status == 200 ? data.flatMap { UpdateCheck.parse($0) } : nil
            // 404 = no release published yet, which counts as "up to date".
            let success = status == 200 || status == 404
            Task { @MainActor in
                self?.handleUpdateResult(release, success: success, userInitiated: userInitiated)
            }
        }.resume()
    }

    func handleUpdateResult(_ release: ReleaseInfo?, success: Bool, userInitiated: Bool) {
        let defaults = UserDefaults.standard
        if success { defaults.set(Date(), forKey: "lastUpdateCheck") }

        guard let r = release, let update = UpdateCheck.newer(r, than: currentVersion) else {
            if success { availableUpdate = nil }
            if userInitiated { info(success ? strings.upToDate(currentVersion.description) : strings.updateFailed) }
            return
        }
        availableUpdate = update
        let skipped = defaults.string(forKey: "skippedUpdateVersion") == update.tag
        let notified = defaults.string(forKey: "notifiedUpdateVersion") == update.tag
        // Never interrupt a meeting alert; the menu item stays until the user looks at it.
        if userInitiated || (!skipped && !notified && !alert.isShowing) {
            defaults.set(update.tag, forKey: "notifiedUpdateVersion")
            showUpdateAlert(update)
        }
    }

    func showUpdateAlert(_ u: ReleaseInfo) {
        let a = NSAlert()
        a.messageText = strings.updateTitle(u.tag)
        a.informativeText = strings.updateInfo(current: currentVersion.description) + "\n\n" + u.whatsNew
        a.addButton(withTitle: strings.download)
        a.addButton(withTitle: strings.releaseNotes)
        a.addButton(withTitle: strings.later)
        a.addButton(withTitle: strings.skipVersion)
        NSApp.activate(ignoringOtherApps: true)
        switch a.runModal() {
        case .alertFirstButtonReturn:
            NSWorkspace.shared.open(u.downloadURL ?? u.pageURL)
        case .alertSecondButtonReturn:
            NSWorkspace.shared.open(u.pageURL)
        case NSApplication.ModalResponse(rawValue: NSApplication.ModalResponse.alertThirdButtonReturn.rawValue + 1):
            UserDefaults.standard.set(u.tag, forKey: "skippedUpdateVersion")
            availableUpdate = nil
        default:
            break
        }
    }

    private func info(_ text: String) {
        let a = NSAlert()
        a.messageText = "MeetingAlert"
        a.informativeText = text
        NSApp.activate(ignoringOtherApps: true)
        a.runModal()
    }
}

#else
// MeetingAlert is a macOS app. On other platforms only MeetingAlertCore (and its tests) builds.
@main
struct MeetingAlertUnsupported {
    static func main() { print("MeetingAlert runs on macOS only.") }
}
#endif
