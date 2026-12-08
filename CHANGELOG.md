# Changelog

Every release needs a section here named exactly like its tag, for example `## [v1.1.0] – 2027-01-15`. The release workflow copies that section into the GitHub release as "What's new", and the app shows it in the update dialog. Write each entry in English and Czech.

Každý release potřebuje sekci pojmenovanou přesně jako jeho tag, například `## [v1.1.0] – 2027-01-15`. Release workflow ji zkopíruje do GitHub releasu jako „Co je nového“ a appka ji ukáže v dialogu s aktualizací. Každou položku piš anglicky i česky.

## [Unreleased]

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
