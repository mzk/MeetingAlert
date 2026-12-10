# MeetingAlert – User guide

🇨🇿 [Český návod](NAVOD.md) · [Back to README](../README.md)

## 1. Install

### Option A: download (no developer tools needed)

1. Download **[MeetingAlert.dmg](https://github.com/mzk/MeetingAlert/releases/latest/download/MeetingAlert.dmg)**.
2. **Verify it.** The app has no Apple Developer ID signature, so this check replaces the one macOS cannot do. You need the [GitHub CLI](https://cli.github.com) (`brew install gh`, then `gh auth login`):
   ```bash
   gh attestation verify ~/Downloads/MeetingAlert.dmg --repo mzk/MeetingAlert
   ```
   It must report a successful verification. It proves the file was built by this repository's release workflow. You can also compare `shasum -a 256 ~/Downloads/MeetingAlert.dmg` with `SHA256SUMS.txt` in the release, but whoever can replace the DMG can replace that file too, so the attestation is the stronger check.
3. Open the DMG and drag **MeetingAlert** to **Applications**.
4. Start it. macOS will say it could not verify the app, because the app is not notarized by Apple. Click **Done**.
5. Open **System Settings → Privacy & Security** and click **Open Anyway** next to MeetingAlert.
6. If macOS says the app **is damaged**, and only after step 2 passed, run `xattr -dr com.apple.quarantine /Applications/MeetingAlert.app` in Terminal.
7. Allow calendar access when asked and choose **📅 → Test the alert**.

To update, download the new `.dmg` and replace the app in Applications.

### Option B: build from source

1. Install the developer tools, once only:
   ```bash
   xcode-select --install
   ```
2. Download the code and build the app:
   ```bash
   git clone https://github.com/mzk/MeetingAlert.git
   cd MeetingAlert
   ./scripts/build-app.sh --install
   ```
3. A **📅** icon appears in the menu bar. When macOS asks for access to your calendars, click **Allow**.
4. Choose **📅 → Test the alert** to see the full-screen alert straight away.

To update later, run `git pull` and then `./scripts/build-app.sh --install` again.

## 2. Connect your calendars

MeetingAlert reads the same calendars as the macOS **Calendar** app. If a calendar is missing:

1. Open **System Settings → Internet Accounts**.
2. Add your Google, Microsoft Exchange/Outlook or iCloud account.
3. Turn on **Calendars** for that account.
4. In MeetingAlert, choose **📅 → Refresh calendars**.

## 3. Choose which calendars to watch

Open **📅 → Calendars (x/y)**. The calendars are grouped by account, each with its color.

- Tick or untick calendars. The menu stays open, so you can change several at once.
- **Enable all** and **Disable all** switch every calendar at once.
- Your choice is saved. Newly added calendars are switched on automatically.

Unticked calendars disappear from the menu bar, from the list and from alerts.

## 4. The menu bar

The title shows the next meeting that has not started yet, up to 12 hours ahead:

```
📅 Sprint planning · in 1 min · for 30 min · 📍 Meeting room 3rd floor
```

- **in X min** appears when the meeting is less than an hour away. Otherwise you see the start time, for example **at 14:00**.
- **for 30 min** is how long the meeting lasts (**for 1 h 30 min** for longer ones).
- **📍** shows the room, taken from the event's *Location*.
- **🎥** shows the call type (Meet, Zoom, Teams…) for online-only meetings.
- **📅⚠️** means MeetingAlert has no calendar access. See *Troubleshooting* below.

While a meeting is running, the title shows that meeting and how much of it is left. For the first 5 minutes it also shows where it is, then the room is dropped to keep the title short:

```
▶︎ Sprint planning · 28 min left · 📍 Meeting room 3rd floor
▶︎ Sprint planning · 16 min left
```

The time left is in whole minutes and the title changes once a minute. When two meetings overlap, the one that ends first is shown. The next meeting is in the dropdown.

## 5. The dropdown list

- The **previous meeting** is shown at the top in grey and cannot be clicked.
- Each meeting shows how long it lasts, for example **· 30 min** or **· 1 h**.
- **▶︎** marks a meeting that is running right now. It has a second, smaller line with the time left and when it ends (**12 min left · ends at 10:30**).
- **📍** is the room and **🎥** means the meeting has an online link.
- Click a meeting to join its call, or to open the Calendar app if it has no link.
- Meetings are grouped under **Today**, **Tomorrow** and **Later**.

## 6. The full-screen alert

The alert appears on **every connected monitor**, over everything else. It shows:

- a big countdown, which turns red with **STARTED** after the start time
- the title, time and calendar
- the 📍 room and/or 🎥 call type
- other meetings starting at the same time

| Key | Action |
| --- | --- |
| **Enter** | Join the online meeting and close the alert. This works only for Google Meet, Zoom, Teams, Webex, Slack and Whereby links. Any other link shows its domain (🔗) and must be clicked. |
| **Esc** | Close the alert. |

Without any action, the alert closes by itself 15 minutes after the start.

### Reminder before the end

A few minutes before a running meeting ends (5 minutes by default), a small panel appears in the top-right corner with a soft sound. It shows **Ends in 5 min**, the meeting's title and, if the next meeting starts within an hour, where to go next. It does not take focus from what you are doing and closes on a click or after 12 seconds. Set to **0 min (at the end)**, it appears right when the meeting ends and says **Ending now**. Meetings no longer than the reminder time are skipped. Change or turn it off in **📅 → Remind before the end**.

## 7. Settings (in the 📅 menu)

| Item | What it does |
| --- | --- |
| **Alert before start** | How early the alert appears: 30 s, 1 min (default), 2 min or 5 min. |
| **Remind before the end** | Small reminder before a running meeting ends: Off, 0 min (at the end), 1, 2, 5 (default) or 10 min. **Try it** shows a sample. |
| **Launch at login** | Starts MeetingAlert automatically when you log in. |
| **Refresh calendars** | Forces a sync. Normally changes show up on their own within a minute. |
| **Test the alert** | Shows a sample alert. |
| **About MeetingAlert** | Shows the version and opens the author's page. |
| **Check for updates…** | Checks right away whether a newer version exists. |
| **Check for updates daily** | On by default. Once a day the app asks GitHub for the latest release; when one is newer, it shows what's new with **Download**, **Release notes**, **Later** and **Skip this version**. Updates are not installed automatically: download the new DMG and replace the app. |

## 8. What does *not* trigger an alert

- All-day events
- Canceled events
- Events you **declined**
- Events in calendars you unticked

## 9. Troubleshooting

**MeetingAlert is not listed in Privacy → Calendars, or shows 📅⚠️**

Reset its permission and start it again:

```bash
tccutil reset Calendar cz.salek.MeetingAlert
open /Applications/MeetingAlert.app
```

After every rebuild the ad-hoc signature changes, so macOS may ask for calendar access again.

**"No calendars found"**: add an account in **System Settings → Internet Accounts** (see section 2).

**A meeting is missing**: check that its calendar is ticked in **📅 → Calendars**, and that the event is not all-day, canceled or declined.

**The room is not shown**: the room must be in the event's *Location* field. Google and Outlook fill it in when you book a room.

**Menu bar text disappears on a MacBook with a notch**: macOS hides menu bar items that do not fit. Close other menu bar apps or shorten the meeting titles.

**Launch at login fails**: add MeetingAlert manually in **System Settings → General → Login Items**.

## 10. Under the hood

- **Sandbox**: the app runs in the macOS App Sandbox with hardened runtime and two entitlements: calendar access and outgoing network connections. It cannot reach your files.
- **Update check**: the only network request. Once a day, if enabled, the app sends an anonymous GET to `https://api.github.com/repos/mzk/MeetingAlert/releases/latest`; GitHub sees your IP address and the app version. Links in the response are accepted only if they point into this repository on github.com.
- **Calendar access** is read-only in practice: the app never creates, edits or deletes events. It reads titles, times, location, notes (only to find a meeting link), the event URL, and your own attendance status (to skip declined events).
- **Stored data**: two preferences, `disabledCalendars` and `leadSeconds`, in the app's sandbox container. Plus the time of the last update check and any version you skipped. Nothing else is written, logged or sent.
- **Links**: a link counts as a meeting only if it is https and its host is exactly one of the known services (for example `meet.google.com` or `*.zoom.us`). Links are opened only when you press Enter or click.
- **Calendar sync**: every 5 minutes, and when you choose *Refresh calendars*, the app asks macOS to sync your calendar accounts. That traffic comes from macOS, the same as with the Calendar app.
- **Timing**: an alert still fires up to 3 minutes after the start, for example right after the Mac wakes, and closes itself 15 minutes after the start.
- **Screen sharing**: the alert and the menu bar title show meeting names and rooms on every display, including one you are sharing.
- **Developer switches**: `MEETINGALERT_LANG=en|cs` forces the UI language, and `MeetingAlert --render-screenshots <dir>` renders the README screenshots from demo data.
