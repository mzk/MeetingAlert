# MeetingAlert

[![CI](https://github.com/mzk/MeetingAlert/actions/workflows/ci.yml/badge.svg)](https://github.com/mzk/MeetingAlert/actions/workflows/ci.yml)

🇬🇧 [English version](README.md)

Malá appka do menu baru na macOS, se kterou nepřehlédneš žádnou schůzku. **Minutu před začátkem zakryje všechny monitory** upozorněním s názvem schůzky, odpočtem, místností a tlačítkem **Připojit se**.

![Celoobrazovkové upozornění](docs/screenshots/alert-cs.png)

V liště nahoře vidíš, co je další, kdy a hlavně **kam jít**. V rozbalovacím menu je šedě předchozí schůzka a pod ní všechno dnešní a zítřejší.

![Lišta a menu](docs/screenshots/menu-cs.png)

## Co umí

- **Upozornění přes celou obrazovku na všech monitorech**, i přes aplikace v režimu celé obrazovky a na jiných plochách. Zvuk zazní při zobrazení a znovu při začátku schůzky.
- **Živý odpočet**, který po začátku schůzky zčervená.
- **Enter tě připojí** ke Google Meet, Zoomu, Microsoft Teams, Webexu, Slack huddle nebo Whereby. **Esc upozornění zavře.**
- **Lišta** ukazuje další schůzku, kdy začíná a místnost (📍) nebo typ hovoru (🎥).
- **Seznam v menu** ukazuje šedě předchozí schůzku a pak dnešní, zítřejší a pozdější. Kliknutím se ke schůzce připojíš.
- **Výběr kalendářů**: vybereš, které kalendáře se mají hlídat. Jsou seskupené podle účtů.
- **Nastavitelný předstih**: 30 s, 1 min, 2 min nebo 5 min.
- **Spouštění po přihlášení.**
- **Přeskakuje** celodenní, zrušené a odmítnuté události.
- **Čeština a angličtina** podle jazyka systému.
- **Soukromí**: kalendáře čte jen lokálně přes macOS EventKit, bez účtů, serverů a sledování.

## Požadavky

- macOS 13 Ventura nebo novější.
- Xcode nebo Command Line Tools (`xcode-select --install`) pro build.
- Kalendáře přidané v aplikaci **Kalendář**, například přes **Nastavení → Internetové účty** pro Google nebo Exchange.

## Stažení

**[⬇︎ Stáhnout MeetingAlert.dmg](https://github.com/mzk/MeetingAlert/releases/latest/download/MeetingAlert.dmg)** je univerzální build pro Macy s Apple Silicon i Intel a vyžaduje macOS 13 nebo novější. Starší verze najdeš na stránce [Releases](https://github.com/mzk/MeetingAlert/releases).

1. Otevři `.dmg` a přetáhni **MeetingAlert** do **Aplikací**.
2. Spusť ho. macOS napíše, že appku nemohl ověřit, protože není notarizovaná Applem. Klikni na **Hotovo**.
3. Otevři **Nastavení systému → Soukromí a zabezpečení** a u MeetingAlertu klikni na **Přesto otevřít**.
4. Povol přístup ke kalendářům a v menu 📅 zvol **Vyzkoušet upozornění**.

Když macOS napíše, že je appka **poškozená**, spusť `xattr -dr com.apple.quarantine /Applications/MeetingAlert.app` a otevři ji znovu.

## Build ze zdrojáků

```bash
git clone https://github.com/mzk/MeetingAlert.git
cd MeetingAlert
./scripts/build-app.sh --install
```

Skript appku sestaví, nainstaluje do `/Applications` a spustí. U appky sestavené na vlastním Macu se varování Gatekeeperu neobjeví.

📖 **[Podrobný návod](docs/NAVOD.md)** popisuje nastavení, všechny položky menu a řešení problémů.

## Vývoj

```bash
swift build                 # build
swift test                  # unit testy (MeetingAlertCore)
./scripts/screenshots.sh    # znovu vyrenderuje docs/screenshots
```

Logika (detekce odkazů, plánování upozornění, formátování textů a překlady) je v `Sources/MeetingAlertCore`. Používá jen Foundation a je pokrytá testy. Appka samotná (AppKit a EventKit) je v `Sources/MeetingAlert`.

CI při každém pushi sestaví a otestuje projekt na macOS i Linuxu, vyrobí `.app` a znovu vyrenderuje screenshoty. Když se screenshoty změní, commitne je.

### Vydání verze

Pushni tag (`git tag v1.0.0 && git push origin v1.0.0`), nebo na GitHubu otevři **Actions → Release → Run workflow** a zadej verzi. Workflow spustí testy, sestaví univerzální `.app` a vydá GitHub release s `MeetingAlert.dmg` a `MeetingAlert.zip`.

Stejné soubory lokálně vyrobí `./scripts/build-app.sh --universal --dmg`. Univerzální build může vyžadovat plné Xcode.

## Licence

[MIT](LICENSE)
