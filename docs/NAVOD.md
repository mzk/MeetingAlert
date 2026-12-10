# MeetingAlert – Návod

🇬🇧 [English guide](GUIDE.md) · [Zpět na README](../README.cs.md)

## 1. Instalace

### Možnost A: stažení (bez vývojářských nástrojů)

1. Stáhni **[MeetingAlert.dmg](https://github.com/mzk/MeetingAlert/releases/latest/download/MeetingAlert.dmg)**.
2. **Ověř ho.** Appka nemá podpis Apple Developer ID, takže tohle ověření nahrazuje kontrolu, kterou macOS udělat nemůže. Potřebuješ [GitHub CLI](https://cli.github.com) (`brew install gh` a pak `gh auth login`):
   ```bash
   gh attestation verify ~/Downloads/MeetingAlert.dmg --repo mzk/MeetingAlert
   ```
   Výsledek musí hlásit úspěšné ověření. Dokazuje, že soubor sestavil release workflow tohohle repozitáře. Můžeš taky porovnat `shasum -a 256 ~/Downloads/MeetingAlert.dmg` se `SHA256SUMS.txt` v releasu. Kdo ale dokáže vyměnit DMG, vymění i tenhle soubor, takže silnější kontrola je atestace.
3. Otevři DMG a přetáhni **MeetingAlert** do **Aplikací**.
4. Spusť ho. macOS napíše, že appku nemohl ověřit, protože není notarizovaná Applem. Klikni na **Hotovo**.
5. Otevři **Nastavení systému → Soukromí a zabezpečení** a u MeetingAlertu klikni na **Přesto otevřít**.
6. Když macOS napíše, že je appka **poškozená**, a až když krok 2 prošel, spusť v Terminálu `xattr -dr com.apple.quarantine /Applications/MeetingAlert.app`.
7. Povol přístup ke kalendářům a zvol **📅 → Vyzkoušet upozornění**.

Aktualizace: stáhni nový `.dmg` a appku v Aplikacích nahraď.

### Možnost B: build ze zdrojáků

1. Nainstaluj vývojářské nástroje (stačí jednou):
   ```bash
   xcode-select --install
   ```
2. Stáhni kód a sestav appku:
   ```bash
   git clone https://github.com/mzk/MeetingAlert.git
   cd MeetingAlert
   ./scripts/build-app.sh --install
   ```
3. V menu baru se objeví ikona **📅**. Když se macOS zeptá na přístup ke kalendářům, klikni na **Povolit**.
4. Zvol **📅 → Vyzkoušet upozornění** a hned uvidíš upozornění přes celou obrazovku.

Aktualizace: `git pull` a pak znovu `./scripts/build-app.sh --install`.

## 2. Připojení kalendářů

MeetingAlert čte stejné kalendáře jako aplikace **Kalendář**. Když nějaký kalendář chybí:

1. Otevři **Nastavení systému → Internetové účty**.
2. Přidej účet Google, Microsoft Exchange/Outlook nebo iCloud.
3. U účtu zapni **Kalendáře**.
4. V MeetingAlertu zvol **📅 → Obnovit kalendáře**.

## 3. Výběr kalendářů

Otevři **📅 → Kalendáře (x/y)**. Kalendáře jsou seskupené podle účtů a u každého je jeho barva.

- Kalendáře zaškrtávej nebo odškrtávej. Menu zůstane otevřené, takže jich jde přepnout víc najednou.
- **Zapnout všechny** a **Vypnout všechny** přepnou všechny kalendáře naráz.
- Výběr se uloží. Nově přidané kalendáře jsou automaticky zapnuté.

Vypnuté kalendáře zmizí z lišty, ze seznamu i z upozornění.

## 4. Lišta nahoře

Titulek ukazuje další schůzku, která ještě nezačala, nejvýš 12 hodin dopředu:

```
📅 Plánování sprintu · za 1 min · na 30 min · 📍 Zasedačka 3. patro
```

- **za X min** se ukazuje, když schůzka začíná do hodiny. Jinak uvidíš čas začátku, například **v 14:00**.
- **na 30 min** je délka schůzky (u delších třeba **na 1 h 30 min**).
- **📍** je místnost, bere se z pole *Místo* v události.
- **🎥** je typ hovoru (Meet, Zoom, Teams…) u čistě online schůzek.
- **📅⚠️** znamená, že appka nemá přístup ke kalendářům. Viz *Řešení problémů*.

Když schůzka probíhá, titulek ukazuje ji a kolik z ní zbývá. Prvních 5 minut ještě i kde se koná, pak místnost zmizí, aby byl titulek krátký:

```
▶︎ Plánování sprintu · zbývá 28 min · 📍 Zasedačka 3. patro
▶︎ Plánování sprintu · zbývá 16 min
```

Zbývající čas je v celých minutách a titulek se mění jednou za minutu. Když se dvě schůzky překrývají, ukáže se ta, která končí dřív. Další schůzku najdeš v rozbalovacím seznamu.

## 5. Rozbalovací seznam

- **Předchozí schůzka** je nahoře šedě a nedá se na ni kliknout.
- U každé schůzky je její délka, například **· 30 min** nebo **· 1 h**.
- **▶︎** označuje schůzku, která právě probíhá. Má druhý, menší řádek s tím, kolik zbývá a kdy končí (**zbývá 12 min · končí v 10:30**).
- **📍** je místnost a **🎥** znamená, že schůzka má online odkaz.
- Kliknutím na schůzku se připojíš k hovoru. Když schůzka nemá odkaz, otevře se Kalendář.
- Schůzky jsou rozdělené do skupin **Dnes**, **Zítra** a **Později**.

## 6. Upozornění přes celou obrazovku

Upozornění se zobrazí na **všech připojených monitorech** a překryje všechno ostatní. Ukazuje:

- velký odpočet, který po začátku zčervená a změní se na **ZAČALO PŘED**
- název, čas a kalendář
- 📍 místnost a/nebo 🎥 typ hovoru
- další schůzky, které začínají ve stejnou dobu

| Klávesa | Akce |
| --- | --- |
| **Enter** | Připojí tě k online schůzce a zavře upozornění. Funguje jen pro odkazy na Google Meet, Zoom, Teams, Webex, Slack a Whereby. Jiný odkaz ukáže svou doménu (🔗) a je potřeba na něj kliknout. |
| **Esc** | Zavře upozornění. |

Když nic neuděláš, upozornění se samo zavře 15 minut po začátku.

### Připomenutí před koncem

Pár minut před koncem probíhající schůzky (výchozí 5 minut) se v pravém horním rohu objeví malý panel s tichým zvukem. Ukáže **Končí za 5 min**, název schůzky a, pokud další schůzka začíná do hodiny, kam jít dál. Nebere fokus tomu, co právě děláš, a zavře se kliknutím nebo po 12 sekundách. Při volbě **0 min (na konci)** se objeví přesně na konci schůzky a ukáže **Právě končí**. Schůzky kratší než nastavený čas připomenutí přeskakuje. Změníš nebo vypneš ho v **📅 → Připomenout před koncem**.

## 7. Nastavení (v menu 📅)

| Položka | Co dělá |
| --- | --- |
| **Upozornit předem** | Jak dlouho předem se upozornění zobrazí: 30 s, 1 min (výchozí), 2 min nebo 5 min. |
| **Připomenout před koncem** | Malé připomenutí před koncem probíhající schůzky: Vypnuto, 0 min (na konci), 1, 2, 5 (výchozí) nebo 10 min. **Vyzkoušet** ukáže ukázku. |
| **Spouštět po přihlášení** | MeetingAlert se spustí sám po přihlášení. |
| **Obnovit kalendáře** | Vynutí synchronizaci. Běžně se změny projeví samy do minuty. |
| **Vyzkoušet upozornění** | Zobrazí ukázkové upozornění. |
| **O aplikaci MeetingAlert** | Ukáže verzi a otevře stránku autora. |
| **Zkontrolovat aktualizace…** | Hned zkontroluje, jestli je k dispozici nová verze. |
| **Kontrolovat aktualizace denně** | Ve výchozím stavu zapnuté. Appka se jednou denně zeptá GitHubu na nejnovější release. Když je novější, ukáže co je nového a tlačítka **Stáhnout**, **Podrobnosti**, **Později** a **Tuto verzi přeskočit**. Aktualizace se neinstalují samy: stáhni nový DMG a appku nahraď. |

## 8. Kdy upozornění *nepřijde*

- U celodenních událostí
- U zrušených událostí
- U událostí, které jsi **odmítl**
- U událostí ve vypnutých kalendářích

## 9. Řešení problémů

**MeetingAlert není v Soukromí → Kalendáře nebo ukazuje 📅⚠️**

Resetuj oprávnění a spusť appku znovu:

```bash
tccutil reset Calendar cz.salek.MeetingAlert
open /Applications/MeetingAlert.app
```

Po každém přebuildění se změní ad-hoc podpis, takže se macOS může na přístup zeptat znovu.

**„Nevidím žádné kalendáře“**: přidej účet v **Nastavení systému → Internetové účty** (viz bod 2).

**Chybí schůzka**: zkontroluj, že její kalendář je zaškrtnutý v **📅 → Kalendáře** a že událost není celodenní, zrušená ani odmítnutá.

**Nevidím místnost**: místnost musí být v poli *Místo* u události. Google i Outlook ho vyplní, když místnost zarezervuješ.

**Na MacBooku s výřezem zmizí text z lišty**: macOS schovává položky, které se do lišty nevejdou. Zavři jiné menubar appky nebo zkrať názvy schůzek.

**Nefunguje spouštění po přihlášení**: přidej MeetingAlert ručně v **Nastavení systému → Obecné → Otevírat při přihlášení**.

## 10. Pod kapotou

- **Sandbox**: appka běží v App Sandboxu macOS s hardened runtime a dvěma oprávněními: přístupem ke kalendářům a odchozím síťovým spojením. K tvým souborům se nedostane.
- **Kontrola aktualizací**: jediný síťový požadavek. Jednou denně, pokud je zapnutá, pošle appka anonymní GET na `https://api.github.com/repos/mzk/MeetingAlert/releases/latest`; GitHub uvidí tvou IP adresu a verzi appky. Odkazy z odpovědi appka přijme, jen když míří do tohohle repozitáře na github.com.
- **Přístup ke kalendářům** je v praxi jen pro čtení: appka nikdy nevytváří, neupravuje ani nemaže události. Čte názvy, časy, místo, poznámky (jen kvůli hledání odkazu na schůzku), URL události a tvou odpověď na pozvánku (kvůli přeskakování odmítnutých).
- **Uložená data**: dvě nastavení, `disabledCalendars` a `leadSeconds`, v kontejneru sandboxu. Dále čas poslední kontroly aktualizací a případně přeskočená verze. Nic jiného se nezapisuje, neloguje ani neodesílá.
- **Odkazy**: za odkaz na schůzku se považuje jen https odkaz, jehož doména přesně odpovídá některé ze známých služeb (třeba `meet.google.com` nebo `*.zoom.us`). Otevře se jen po stisku Enter nebo kliknutí.
- **Synchronizace kalendářů**: každých 5 minut a při *Obnovit kalendáře* appka požádá macOS o synchronizaci kalendářových účtů. Ten provoz posílá macOS, stejně jako u aplikace Kalendář.
- **Načasování**: upozornění se zobrazí ještě až 3 minuty po začátku, třeba hned po probuzení Macu, a samo se zavře 15 minut po začátku.
- **Sdílení obrazovky**: upozornění i titulek v liště ukazují názvy schůzek a místnosti na všech monitorech, i na tom, který právě sdílíš.
- **Vývojářské přepínače**: `MEETINGALERT_LANG=en|cs` vynutí jazyk a `MeetingAlert --render-screenshots <složka>` vyrenderuje screenshoty do README z ukázkových dat.
