# Changelog

Every release needs a section here named exactly like its tag, for example `## [v1.1.0] – 2027-01-15`. The release workflow copies that section into the GitHub release as "What's new", and the app shows it in the update dialog. Write each entry in English and Czech.

Každý release potřebuje sekci pojmenovanou přesně jako jeho tag, například `## [v1.1.0] – 2027-01-15`. Release workflow ji zkopíruje do GitHub releasu jako „Co je nového“ a appka ji ukáže v dialogu s aktualizací. Každou položku piš anglicky i česky.

## [Unreleased]

**EN**
- About now opens the app's own page on the author's website.

**CS**
- O aplikaci teď otevře vlastní stránku appky na webu autora.

## [v1.2.0] – 2026-12-10

**EN**
- The menu bar title, the dropdown and the alert show how long a meeting lasts ("for 30 min").
- During a meeting the menu bar title shows the time left in it, and the room only for the first 5 minutes. It changes once a minute. In the dropdown the running meeting has a second line with the time left and end time.
- Small reminder in the top-right corner 0–10 minutes before a meeting ends (5 min by default, 0 = at the end). It does not take focus and can be turned off in "Remind before the end".

**CS**
- Lišta, menu i upozornění ukazují, jak dlouho schůzka trvá („na 30 min“).
- Během schůzky titulek v liště ukazuje, kolik z ní zbývá, a místnost jen prvních 5 minut. Mění se jednou za minutu. V menu má probíhající schůzka druhý řádek s tím, kolik zbývá a kdy končí.
- Malé připomenutí v pravém horním rohu 0–10 minut před koncem schůzky (výchozí 5 min, 0 = na konci). Nebere fokus a dá se vypnout v „Připomenout před koncem“.

## [v1.1.1] – 2026-12-08

**EN**
- Connecting or disconnecting a monitor while an alert is up no longer leaves two alerts stacked on one screen: the alert is redrawn for the current monitors.

**CS**
- Připojení nebo odpojení monitoru během upozornění už nenechá dvě upozornění přes sebe na jedné obrazovce: upozornění se překreslí podle aktuálních monitorů.

## [v1.1.0] – 2026-12-07

**EN**
- The app now runs in the App Sandbox with the hardened runtime, and asks only for calendars and outgoing connections.
- Join links are matched strictly: lookalike domains are ignored, and Enter joins only known meeting services.
- Daily check for new versions, with what's new and a download link. It can be turned off.
- About menu item.
- Releases come with SHA-256 checksums and a signed build-provenance attestation.

**CS**
- Appka běží v App Sandboxu s hardened runtime a žádá jen o kalendáře a odchozí spojení.
- Odkazy na schůzky se kontrolují přísně: podvržené domény appka ignoruje a Enter připojí jen ke známým službám.
- Jednou denně kontrola nové verze s přehledem novinek a odkazem ke stažení. Dá se vypnout.
- Položka O aplikaci.
- Releasy mají kontrolní součty SHA-256 a podepsanou atestaci původu buildu.

## [v1.0.0] – 2026-12-07

**EN**
- Full-screen alert on every monitor before a meeting starts, with a countdown, room and a Join button.
- Menu bar shows the next meeting, when it starts and where to go; the dropdown lists the previous meeting and upcoming ones.
- Calendar picker, adjustable lead time (30 s – 5 min) and launch at login.

**CS**
- Před začátkem schůzky upozornění přes celou obrazovku na všech monitorech, s odpočtem, místností a tlačítkem Připojit se.
- Lišta ukazuje další schůzku, kdy začíná a kam jít; menu ukazuje předchozí a nadcházející schůzky.
- Výběr kalendářů, nastavitelný předstih (30 s – 5 min) a spouštění po přihlášení.
