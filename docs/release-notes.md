## Download

**[MeetingAlert.dmg](https://github.com/mzk/MeetingAlert/releases/latest/download/MeetingAlert.dmg)** is a universal build for Apple Silicon and Intel Macs and needs macOS 13 or later.

1. **Verify the download.** The app is not signed with an Apple Developer ID, so check that this repository's release workflow built it. You need the [GitHub CLI](https://cli.github.com):
   ```bash
   gh attestation verify ~/Downloads/MeetingAlert.dmg --repo mzk/MeetingAlert
   ```
2. Open the `.dmg` and drag **MeetingAlert** to **Applications**.
3. Start MeetingAlert. macOS will say it could not verify the app. Click **Done**, then open **System Settings → Privacy & Security** and click **Open Anyway**.
4. Allow access to your calendars. A 📅 icon appears in the menu bar.

If macOS says the app **is damaged**, and only if step 1 passed, run `xattr -dr com.apple.quarantine /Applications/MeetingAlert.app`.

---

## Stažení

**[MeetingAlert.dmg](https://github.com/mzk/MeetingAlert/releases/latest/download/MeetingAlert.dmg)** je univerzální build pro Macy s Apple Silicon i Intel a vyžaduje macOS 13 nebo novější.

1. **Ověř stažený soubor.** Appka není podepsaná certifikátem Apple Developer ID, takže si ověř, že ji sestavil release workflow tohohle repozitáře. Potřebuješ [GitHub CLI](https://cli.github.com):
   ```bash
   gh attestation verify ~/Downloads/MeetingAlert.dmg --repo mzk/MeetingAlert
   ```
2. Otevři `.dmg` a přetáhni **MeetingAlert** do **Aplikací**.
3. Spusť MeetingAlert. macOS napíše, že appku nemohl ověřit. Klikni na **Hotovo**, pak otevři **Nastavení systému → Soukromí a zabezpečení** a klikni na **Přesto otevřít**.
4. Povol přístup ke kalendářům. V menu baru se objeví ikona 📅.

Když macOS napíše, že je appka **poškozená**, a jen pokud krok 1 prošel, spusť `xattr -dr com.apple.quarantine /Applications/MeetingAlert.app`.
