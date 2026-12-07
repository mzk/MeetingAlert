# MeetingAlert

[![CI](https://github.com/mzk/MeetingAlert/actions/workflows/ci.yml/badge.svg)](https://github.com/mzk/MeetingAlert/actions/workflows/ci.yml)

🇨🇿 [Česká verze](README.cs.md)

A small menu bar app for macOS that makes sure you never miss a meeting. **One minute before a meeting starts, it covers every monitor** with the meeting's name, a countdown, the room and a **Join** button.

![Full-screen alert](docs/screenshots/alert-en.png)

The menu bar shows what is next, when, and **where to go**. The dropdown lists the previous meeting (greyed out) and everything coming up today and tomorrow.

![Menu bar and dropdown](docs/screenshots/menu-en.png)

## Features

- **Full-screen alert on all monitors**, even over full-screen apps and other Spaces, with a sound when it appears and again when the meeting starts.
- **Live countdown** that turns red once the meeting has started.
- **Press Enter to join** Google Meet, Zoom, Microsoft Teams, Webex, Slack huddles or Whereby. **Press Esc to close.**
- **Menu bar title** with the next meeting, when it starts, and the room (📍) or call type (🎥).
- **Dropdown list** showing the previous meeting in grey, plus today's, tomorrow's and later meetings. Click a meeting to join it.
- **Calendar picker**: choose which calendars to watch, grouped by account.
- **Adjustable lead time**: 30 s, 1 min, 2 min or 5 min.
- **Launch at login.**
- **Skips** all-day, canceled and declined events.
- **English and Czech** UI, picked from your system language.
- **Private**: reads calendars locally through macOS EventKit, with no accounts, servers or tracking.

## Requirements

- macOS 13 Ventura or later.
- Xcode or the Command Line Tools (`xcode-select --install`) to build.
- Calendars added in the macOS **Calendar** app, for example through **System Settings → Internet Accounts** for Google or Exchange.

## Install

```bash
git clone https://github.com/mzk/MeetingAlert.git
cd MeetingAlert
./scripts/build-app.sh --install
```

This builds the app, copies it to `/Applications` and starts it. Allow calendar access when asked, then choose **Test the alert** in the 📅 menu.

There is also a prebuilt `MeetingAlert.zip` on the [Releases](https://github.com/mzk/MeetingAlert/releases) page. It is ad-hoc signed, not notarized, so after unzipping run:

```bash
xattr -dr com.apple.quarantine /Applications/MeetingAlert.app
```

📖 **[Full user guide](docs/GUIDE.md)** covers setup, every menu item and troubleshooting.

## Development

```bash
swift build                 # build
swift test                  # unit tests (MeetingAlertCore)
./scripts/screenshots.sh    # re-render docs/screenshots
```

| Path | What it holds |
| --- | --- |
| `Sources/MeetingAlertCore` | Pure logic: link detection, scheduling, formatting, strings. Foundation only and fully unit-tested. |
| `Sources/MeetingAlert` | The AppKit and EventKit app: menu bar, full-screen alert and screenshot renderer. |
| `Tests/MeetingAlertCoreTests` | XCTest suite. It also runs on Linux. |
| `App/` | `Info.plist` and localized permission texts. |
| `scripts/` | App bundling and screenshots. |

CI runs on every push. It builds and tests on macOS and Linux, builds the `.app`, and re-renders the screenshots, committing them if they changed. Pushing a `v*` tag publishes a release with the zipped app.

## License

[MIT](LICENSE)
