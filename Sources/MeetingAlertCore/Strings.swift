import Foundation

/// UI language. Czech when the user's preferred language is Czech, English otherwise.
public enum Language: String, CaseIterable {
    case en, cs

    public static func from(preferredLanguages: [String]) -> Language {
        guard let first = preferredLanguages.first?.lowercased() else { return .en }
        return first.hasPrefix("cs") ? .cs : .en
    }

    public static var current: Language {
        if let forced = ProcessInfo.processInfo.environment["MEETINGALERT_LANG"], let l = Language(rawValue: forced) {
            return l
        }
        return from(preferredLanguages: Locale.preferredLanguages)
    }
}

/// All user-facing strings.
public struct Strings {
    public let lang: Language
    public init(_ lang: Language = .current) { self.lang = lang }

    private func t(_ en: String, _ cs: String) -> String { lang == .cs ? cs : en }

    // Alert
    public var startsIn: String { t("STARTS IN", "ZAČÍNÁ ZA") }
    public var startedAgo: String { t("STARTED", "ZAČALO PŘED") }
    public var join: String { t("Join (Enter)", "Připojit se (Enter)") }
    public var dismiss: String { t("Close (Esc)", "Zavřít (Esc)") }
    /// Button for links that are not a known meeting service (no Enter shortcut).
    public func openLink(_ host: String) -> String { t("Open link: \(host)", "Otevřít odkaz: \(host)") }
    public var untitled: String { t("(untitled)", "(bez názvu)") }
    public var alsoNow: String { t("Also at this time: ", "Ve stejnou dobu také: ") }

    // Menu
    public var today: String { t("Today", "Dnes") }
    public var tomorrow: String { t("Tomorrow", "Zítra") }
    public var yesterday: String { t("Yesterday", "Včera") }
    public var later: String { t("Later", "Později") }
    public var noUpcoming: String { t("No upcoming events", "Žádné nadcházející události") }
    public var noAccess: String { t("⚠️ No access to calendars", "⚠️ Chybí přístup ke kalendářům") }
    public var openPrivacy: String { t("Open Settings → Privacy → Calendars", "Otevřít Nastavení → Soukromí → Kalendáře") }
    public var requestAccess: String { t("Request access", "Požádat o přístup") }
    public var noCalendars: String { t("No calendars found", "Nevidím žádné kalendáře") }
    public var addAccount: String { t("Add an account: Settings → Internet Accounts", "Přidej účet: Nastavení → Internetové účty") }
    public var noneSelected: String { t("No calendar selected (see Calendars below)", "Nemáš vybraný žádný kalendář (níže v menu Kalendáře)") }
    public func calendars(active: Int, total: Int) -> String { t("Calendars", "Kalendáře") + " (\(active)/\(total))" }
    public var enableAll: String { t("Enable all", "Zapnout všechny") }
    public var disableAll: String { t("Disable all", "Vypnout všechny") }
    public var other: String { t("Other", "Ostatní") }
    public var testAlert: String { t("Test the alert", "Vyzkoušet upozornění") }
    public var alertBefore: String { t("Alert before start", "Upozornit předem") }
    public var remindBeforeEnd: String { t("Remind before the end", "Připomenout před koncem") }
    public var off: String { t("Off", "Vypnuto") }
    public var tryIt: String { t("Try it", "Vyzkoušet") }
    public var launchAtLogin: String { t("Launch at login", "Spouštět po přihlášení") }
    public var refresh: String { t("Refresh calendars", "Obnovit kalendáře") }
    public var quit: String { t("Quit MeetingAlert", "Ukončit MeetingAlert") }
    public var loginFailed: String { t("Could not set launch at login", "Nepodařilo se nastavit spouštění po přihlášení") }
    public var loginFailedHint: String {
        t("Add MeetingAlert manually in Settings → General → Login Items.",
          "Přidej MeetingAlert ručně v Nastavení → Obecné → Otevírat při přihlášení.")
    }
    public var demoTitle: String { t("Sprint planning", "Plánování sprintu") }
    public var demoRoom: String { t("Meeting room 3rd floor", "Zasedačka 3. patro") }

    // About & updates
    public var about: String { t("About MeetingAlert", "O aplikaci MeetingAlert") }
    public func version(_ v: String) -> String { t("Version \(v)", "Verze \(v)") }
    public var checkNow: String { t("Check for updates…", "Zkontrolovat aktualizace…") }
    public var checkDaily: String { t("Check for updates daily", "Kontrolovat aktualizace denně") }
    public func updateAvailableMenu(_ v: String) -> String { t("⬆︎ New version \(v) available…", "⬆︎ Je k dispozici nová verze \(v)…") }
    public func updateTitle(_ v: String) -> String { t("MeetingAlert \(v) is available", "Je k dispozici MeetingAlert \(v)") }
    public func updateInfo(current: String) -> String { t("You have version \(current). What's new:", "Máš verzi \(current). Co je nového:") }
    public var download: String { t("Download", "Stáhnout") }
    public var releaseNotes: String { t("Release notes", "Podrobnosti") }
    public var skipVersion: String { t("Skip this version", "Tuto verzi přeskočit") }
    public func upToDate(_ v: String) -> String { t("You're up to date (version \(v)).", "Máš nejnovější verzi (\(v)).") }
    public var updateFailed: String { t("Could not check for updates. Try again later.", "Aktualizace se nepodařilo zkontrolovat. Zkus to později.") }

    public func inMinutes(_ m: Int) -> String { t("in \(m) min", "za \(m) min") }
    public func at(_ time: String) -> String { t("at \(time)", "v \(time)") }
    /// How long a meeting lasts, e.g. "for 30 min" / "na 30 min".
    public func lasting(_ d: String) -> String { t("for \(d)", "na \(d)") }
    /// Time left in a running meeting, e.g. "12 min left" / "zbývá 12 min".
    public func left(_ d: String) -> String { t("\(d) left", "zbývá \(d)") }
    /// Headline of the end reminder, e.g. "Ends in 5 min" / "Končí za 5 min".
    public func endsIn(_ d: String) -> String { t("Ends in \(d)", "Končí za \(d)") }
    public func endsAt(_ time: String) -> String { t("ends at \(time)", "končí v \(time)") }
    public var endsNow: String { t("Ending now", "Právě končí") }
    public var atTheEnd: String { t("0 min (at the end)", "0 min (na konci)") }
    public var nextUp: String { t("Next: ", "Další: ") }
}
