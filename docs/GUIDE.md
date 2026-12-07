# MeetingAlert – User guide

🇨🇿 [Český návod](NAVOD.md) · [Back to README](../README.md)

## 1. Install

### Option A: download (no developer tools needed)

1. Download **[MeetingAlert.dmg](https://github.com/mzk/MeetingAlert/releases/latest/download/MeetingAlert.dmg)**, open it and drag **MeetingAlert** to **Applications**.
2. Start it. macOS will say it could not verify the app, because the app is not notarized by Apple. Click **Done**.
3. Open **System Settings → Privacy & Security** and click **Open Anyway** next to MeetingAlert.
4. If macOS says the app **is damaged**, run `xattr -dr com.apple.quarantine /Applications/MeetingAlert.app` in Terminal.
5. Allow calendar access when asked and choose **📅 → Test the alert**.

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
📅 Sprint planning · in 1 min · 📍 Meeting room 3rd floor
```

- **in X min** appears when the meeting is less than an hour away. Otherwise you see the start time, for example **at 14:00**.
- **📍** shows the room, taken from the event's *Location*.
- **🎥** shows the call type (Meet, Zoom, Teams…) for online-only meetings.
- **📅⚠️** means MeetingAlert has no calendar access. See *Troubleshooting* below.

## 5. The dropdown list

- The **previous meeting** is shown at the top in grey and cannot be clicked.
- **▶︎** marks a meeting that is running right now.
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
| **Enter** | Join the online meeting and close the alert. |
| **Esc** | Close the alert. |

Without any action, the alert closes by itself 15 minutes after the start.

## 7. Settings (in the 📅 menu)

| Item | What it does |
| --- | --- |
| **Alert before start** | How early the alert appears: 30 s, 1 min (default), 2 min or 5 min. |
| **Launch at login** | Starts MeetingAlert automatically when you log in. |
| **Refresh calendars** | Forces a sync. Normally changes show up on their own within a minute. |
| **Test the alert** | Shows a sample alert. |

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
