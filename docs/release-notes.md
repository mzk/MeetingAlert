## Download

**[MeetingAlert.dmg](https://github.com/mzk/MeetingAlert/releases/latest/download/MeetingAlert.dmg)** is a universal build for Apple Silicon and Intel Macs and needs macOS 13 or later.

1. Open the `.dmg` and drag **MeetingAlert** to **Applications**.
2. Start MeetingAlert from Applications. macOS will say it could not verify the app, because the app is not notarized by Apple. Click **Done**.
3. Open **System Settings → Privacy & Security**, scroll down and click **Open Anyway** next to MeetingAlert, then confirm.
4. Allow access to your calendars. A 📅 icon appears in the menu bar.

If macOS says the app **is damaged**, run this in Terminal and open the app again:

```bash
xattr -dr com.apple.quarantine /Applications/MeetingAlert.app
```

---

## Stažení

**[MeetingAlert.dmg](https://github.com/mzk/MeetingAlert/releases/latest/download/MeetingAlert.dmg)** je univerzální build pro Macy s Apple Silicon i Intel a vyžaduje macOS 13 nebo novější.

1. Otevři `.dmg` a přetáhni **MeetingAlert** do **Aplikací**.
2. Spusť MeetingAlert z Aplikací. macOS napíše, že appku nemohl ověřit, protože není notarizovaná Applem. Klikni na **Hotovo**.
3. Otevři **Nastavení systému → Soukromí a zabezpečení**, sjeď dolů a u MeetingAlertu klikni na **Přesto otevřít**, pak potvrď.
4. Povol přístup ke kalendářům. V menu baru se objeví ikona 📅.

Když macOS napíše, že je appka **poškozená**, spusť v Terminálu tohle a appku otevři znovu:

```bash
xattr -dr com.apple.quarantine /Applications/MeetingAlert.app
```
