# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

MeetingAlert is a macOS menu bar app (SwiftPM, no Xcode project) that reads local calendars through
EventKit and, shortly before a meeting starts, covers every monitor with a full-screen alert
carrying a countdown and a Join button. UI is bilingual (English/Czech).

## Commands

```bash
swift build                      # debug build
swift test                       # all unit tests (MeetingAlertCore only)
swift test --filter ScheduleTests          # one suite
swift test --filter ScheduleTests/dueWithinLead   # one test
./scripts/build-app.sh                     # build/MeetingAlert.app + .zip
./scripts/build-app.sh --install           # same, then copy to /Applications and launch
./scripts/build-app.sh --universal --dmg   # arm64+x86_64, plus build/MeetingAlert.dmg (may need full Xcode)
./scripts/screenshots.sh                   # re-render docs/screenshots/*.png
```

`VERSION=v1.2.0 ./scripts/build-app.sh` stamps the bundle version. `build-app.sh` does `rm -rf build`
before bundling, ad-hoc codesigns with the hardened runtime and `App/MeetingAlert.entitlements`
(App Sandbox, calendars, and outgoing network for the update check — nothing else), and is the only thing that produces an
`.app` — `swift build` alone yields a bare executable that cannot ask for calendar permission.
`NO_SANDBOX=1 ./scripts/build-app.sh` signs without the sandbox and hardened runtime, for debugging
only. Because the app is sandboxed, its `UserDefaults` live in
`~/Library/Containers/cz.salek.MeetingAlert/`, not `~/Library/Preferences/`.

CI (`.github/workflows/ci.yml`) runs `swift build`, `swift test`, the bundle script and the
screenshot script on macOS, plus `swift test` in a `swift:6.0` Linux container. If a change alters
rendered screenshots, a separate `commit-screenshots` job commits the new PNGs to `main`.

Workflow security rules: default `permissions: contents: read`; write access only in jobs that run
no repository code (`commit-screenshots`, release `publish`); every action pinned to a full commit
SHA with the tag in a comment; `persist-credentials: false` on read-only checkouts. Releases
(`release.yml`) build on macOS with a read-only token, then `publish` verifies `SHA256SUMS.txt`,
creates a build-provenance attestation and runs `gh release create`.

The bundle is ad-hoc signed with hardened runtime and App Sandbox
(`App/MeetingAlert.entitlements`: sandbox, calendars, network client). The daily update check
(`AppDelegate.checkForUpdates`) is the app's only network request — keep it that way and document
any new one in README/GUIDE "Under the hood". Updates are notify-and-download, not self-installing. `NO_SANDBOX=1 ./scripts/build-app.sh`
signs without both, for debugging only. A new capability that needs another entitlement must be
added there deliberately.

## Architecture

Two targets, split by testability — this split is the main design constraint:

- **`Sources/MeetingAlertCore`** (library, Foundation only, compiles on Linux): all decision logic.
  - `Meeting` — EventKit-free value type; `isRelevant` (skips all-day/canceled/declined),
    `occurrenceKey` (`id|start`, because recurring events share one `id`), and computed
    `joinURL` / `place`.
  - `Schedule` — `upcoming`/`previous`/`next`/`current`/`due`/`endingSoon`. `due` takes the set of
    already-alerted occurrence keys and a `grace` window so an alert still fires if the Mac woke up
    late. `current` is the running meeting that ends first; `endingSoon` drives the end reminder
    and skips meetings no longer than its lead.
  - `LinkFinder` — extracts URLs from event URL, location, then notes and returns a `JoinLink`.
    A link is a known service only if it is https, has no user info, its host matches the
    allowlist exactly (`meet.google.com`, `zoom.us` and subdomains, …) and the path fits. The
    event's own https URL is the only fallback and is returned as an unknown service. Invites
    come from strangers, so keep matching strict and add a spoofing test for every new service.
    `placeText` returns nil when the location is only a link.
  - `Update` — `Version` (semver compare), `UpdateCheck` (GitHub latest-release URL, daily
    `isDue`, `parse` that rejects drafts/pre-releases and any link outside
    `github.com/mzk/MeetingAlert/`, `whatsNew` text for the dialog), `ReleaseInfo`.
  - `Format` — every user-visible string shape (menu bar title lines, menu line, countdown, day
    header, durations, end-reminder text). A running meeting's place shows only for
    `placeVisibleAfterStart` (5 min). Times left are whole minutes rounded up, so the menu bar
    title changes only once a minute.
  - `Strings` / `Language` — all copy, as `t(en, cs)` pairs. Language comes from
    `Locale.preferredLanguages`, overridable with the `MEETINGALERT_LANG` env var (`en`/`cs`),
    which is how screenshots are rendered in both languages.

- **`Sources/MeetingAlert`** (executable, AppKit + EventKit + ServiceManagement, macOS only):
  thin shell, entirely wrapped in `#if canImport(AppKit)`.
  - `CalendarService` — EventKit access, calendar list, `fetch()` over −24 h…+36 h; disabled
    calendars are persisted in `UserDefaults` key `disabledCalendars` (lead time: `leadSeconds`).
  - `AlertView` / `AlertController` — one borderless `.screenSaver`-level window per `NSScreen`,
    `collectionBehavior` set so it appears over full-screen apps and all Spaces; a 0.5 s timer
    updates the countdown, auto-closes 15 min after start. Backgrounds are drawn in `draw(_:)`
    (not layer colors) so they also appear in offscreen screenshot renders.
  - `EndReminderController` — small non-activating `NSPanel` top-right before a meeting ends
    (`endLeadSeconds`: negative = off, 0 = at the end, default 300), closes on click or after 12 s. The menu bar title is
    always one line (`Format.menuBarTitle`); the running meeting's dropdown item gets a second,
    smaller line (`RunningMenuItem`, text from `Format.menuDetail`).
  - `AppDelegate` — `@main`, accessory activation policy, 5 s tick: refetch every 12 ticks,
    `refreshSourcesIfNecessary()` every 60, fire due alerts, rebuild the menu bar title. Also
    reloads on `.EKEventStoreChanged` and on wake from sleep.
  - `Screenshots.swift` — `MeetingAlert --render-screenshots <dir>` renders README images from the
    app's own views at a frozen reference date/timezone, with no permissions, so CI can run it.

Rule of thumb: new logic belongs in `MeetingAlertCore` with a test in
`Tests/MeetingAlertCoreTests` (Swift Testing: `@Suite` / `@Test` / `#expect`); the AppKit target
should stay a renderer and event pump. Anything added to `Strings` needs both language variants.

`App/Info.plist` and `App/cs.lproj/InfoPlist.strings` hold the bundle metadata and the localized
calendar-permission prompt; they are copied into the bundle by `build-app.sh`.

## Docs

`README.md` / `README.cs.md` and `docs/GUIDE.md` / `docs/NAVOD.md` are kept in parallel English and
Czech versions — update both. Screenshots in `docs/` are generated, never hand-edited.

## Releases

`CHANGELOG.md` must have a `## [vX.Y.Z]` section (English and Czech) before tagging; the release
workflow copies it into the release notes and fails without it. The app's update dialog shows the
text before the first `---` of the release notes.
