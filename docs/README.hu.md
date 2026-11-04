# concept_chat, magyar leírás

[English README](../README.md) | Az események és exportok listája csak angolul van az angol README-ben.

Chat FiveM-re, ami az alap `chat` resource helyére lép. Az alap chatre írt scriptek változtatás nélkül működnek: ugyanazok az események, exportok, template-ek, javaslatok és módok. Saját megvalósítás, az alap chat kódjából semmit nem használ.

## Követelmények

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 vagy újabb, a chat előtt elindítva. A manifest függőségként jelöli, nélküle a chat nem indul.
- Amit a bridge kér: 6116-os vagy újabb szerver artifact, OneSync, ox_lib és oxmysql (bridge 1.1.0-tól).
- Framework nem kötelező. Framework nélkül a `Config.Names = 'character'` a `Config.Fallback` következő elemét mutatja.
- Opcionális: concept_ui, concept_hud (pozíció).

## Telepítés

1. Vedd ki az alap chatet: töröld a mappáját vagy állítsd le.
2. Telepítsd a concept_bridge-et és amit kér.
3. Tedd ezt a mappát a `resources` mappába, és nevezd át `chat`-re.
4. A `server.cfg` sorrendje:

   ```cfg
   ensure oxmysql
   ensure ox_lib
   # ide jön a framework és az inventory
   ensure concept_bridge
   ensure chat
   add_ace group.admin concept_chat.demo allow
   add_ace group.admin concept_chat.edit allow
   ```

5. Ha a `server.cfg`-ben `set resources_useSystemChat true` áll, írd át `false`-ra. `true` mellett a szerver a FiveM beépített chatjét tölti be.
6. Játékban: `/cchatdemo` megmutat mindent, a `/cchattest` (concept_ui mellett `/cstest`) mindent letesztel és megírja a `selftest_results.md` fájlt.

A mappa maradhat `concept_chat` is. Ilyenkor a `provide 'chat'` lefedi a `dependency 'chat'`-es resource-okat, de az `exports.chat:*` hívások csak `chat` mappanévvel mennek.

## Beállítás

A `config.lua` elején: `Config.Locale` (en, hu, de, es, fr, it, pl, pt), `Config.Names` (`character`, `player`, `both`, `id`, `anonymous`), `Config.Theme`, `Config.Accent`, `Config.NameColor`, `Config.CommandColor`, `Config.TextColor`, `Config.Scale`, `Config.Debug`. Lejjebb: pozíció, gomb, elhalványulás, üzenetlimit és cooldown, `Config.Fallback` és `Config.NameFormat` (például `'[{id}] {name}'`), a `/me`, `/do`, `/ooc`, `/looc` parancsok (alapból kikapcsolva), parancs javaslatok (`Config.Suggestions`, `Config.SuggestValues`), chat_theme betöltés és txAdmin bejelentések. Az OOC hatóköre a `Config.Commands` `scope` mezőjével állítható: `'global'` mindenkinek szól, `'local'` csak a közelben lévőknek (`distance` méteren belül). A `/clear` kiüríti a saját chatedet (`Config.ClearCommand`). A játékosok üzenetei a szerver konzolba is bekerülnek, mint az alap chatnél; a `Config.ConsoleLog = false` ezt kikapcsolja.

## Stílus, fülek és szerkesztő

Az üzenetlista öt stílusban jelenhet meg: `classic`, `glass`, `depth`, `neon`, `minimal` (`Config.Style`), a játékos a `/chatstyle` paranccsal vált. A `Config.Tabs` Összes / IC / OOC füleket tesz az üzenetek fölé, Ctrl+Tab vált köztük. A `Config.Input` a beviteli sáv formája (`classic`, `slim`, `pill`), a `Config.Opacity` a háttér erőssége (0 = nincs panel). A `/editchat` panelen minden élőben állítható: "Mentés nekem" csak a játékosnak szól, "Mentés mindenkinek" a `concept_chat.edit` ACE-szal megy (`chat_settings.json`, a konzolban az `editchat reset` visszaállít). Görgetés: egérgörgő vagy PageUp / PageDown.

## Concept Bridge

A karakternevek a bridge `Framework` moduljából jönnek, az `item` javaslatok az `Inventory` moduljából, így minden framework és inventory működik, amit a bridge ismer. Az indulási sor mutatja, melyik frameworköt találta a bridge. A FiveM `dependency` nem ellenőriz verziót, ezért 1.0.0 vagy újabb bridge kell. ESX-nél a név a `firstName` és `lastName` mezőkből jön; ha a te ESX-ed máshol tárolja, a chat a `Config.Fallback` következő nevét mutatja.

## Kompatibilitás

Az alap chat összes eseménye és exportja (`chat:addMessage`, `chatMessage`, `chat:addSuggestion`, `chat:addTemplate`, `chat:clear`, `addMessage`, `registerMessageHook`, `registerMode` és a többi), `provide 'chat'`, `chat_theme` témák. ox_core, Qbox, QBCore, ESX vagy framework nélkül, concept_ui-val vagy anélkül.

<!-- config-reference -->
## Beállítások áttekintése

A `config.lua` minden beállítása. A fájlban lévő megjegyzések részletesebben leírják.

| Kulcs | Alapérték | Mit csinál |
|---|---|---|
| `Config.Locale` | `'en'` | Nyelv (en, hu, de, fr, es, it, pl, pt) |
| `Config.Names` | `'character'` | Név az üzeneteken: character, player, both, id, anonymous |
| `Config.Theme` | `'default'` | default, midnight vagy light |
| `Config.Accent` | `'#0055c4'` | Fő szín: sávok, címkék, a neon csík |
| `Config.NameColor` | `'#0055c4'` | Névcímke a játékos üzeneteken |
| `Config.CommandColor` | `'#ffbe1e'` | CMD címke /parancs gépelésekor |
| `Config.TextColor` | `''` | Üzenet szöveg; '' = a témáé |
| `Config.Scale` | `1.0` | Chat méret |
| `Config.Style` | `'classic'` | Üzenetlista stílus: classic, glass, depth, neon, minimal |
| `Config.StyleCommand` | `'chatstyle'` | Parancs a saját stílushoz; false = nincs |
| `Config.Input` | `'classic'` | Beviteli sáv: classic, slim, pill |
| `Config.Opacity` | `100` | Stílus hátterek erőssége, 0-100 |
| `Config.EditCommand` | `'editchat'` | Chat szerkesztő parancs; false = nincs |
| `Config.EditPermission` | `'concept_chat.edit'` | ACE, amivel mindenkinek menthető a szerkesztő |
| `Config.PlayerSettings` | `true` | A játékosok saját beállításai; false = csak a szerveré |
| `Config.Tabs` | `enabled, mouse, ooc, modes` | All, IC és OOC fülek, és mi számít OOC-nak |
| `Config.Tabs.routeByTab` | `true` | Az OOC fülön írt sima üzenet OOC-ként megy ki, az IC fülön IC-ként |
| `Config.Debug` | `false` | Több konzol sor |
| `Config.Position` | `'top-left'` | top-left, middle-left vagy bottom-left |
| `Config.HudPosition` | `'middle-left'` | Hely amíg a concept_hud fut; false = Position marad |
| `Config.Key` | `'t'` | Megnyitó billentyű (átállítható) |
| `Config.Mode` | `'fade'` | fade, always vagy hidden |
| `Config.ModeCommand` | `'chatmode'` | Mód váltó parancs; false = ki |
| `Config.FadeSeconds` | `9` | Másodperc, mielőtt az új üzenet elhalványul |
| `Config.MaxMessages` | `100` | Megőrzött üzenetek száma |
| `Config.CooldownMs` | `600` | Minimum ms két üzenet között játékosonként (szerver) |
| `Config.Fallback` | `{ 'rp', 'player' }` | Tartalék nevek, ha a fő hiányzik |
| `Config.NameFormat` | `'{name}'` | Név sablon: {name}, {id}, {rp}, {player}, {steam} |
| `Config.Commands` | `me, do, ooc, looc (off)` | Beépített /me /do /ooc /looc távolsággal és színnel |
| `Config.SuggestValues` | `players, items, vehicles, weather` | Érték listák, amiket a chat felajánl |
| `Config.Suggestions` | `{}` | Súgó és értékek saját leírás nélküli parancsokhoz |
| `Config.Demo` | `{ command = 'cchatdemo', permission = 'concept_chat.demo' }` | /cchatdemo parancs és ACE; false eltávolítja |
| `Config.Selftest` | `{ enabled = true, command = 'cchattest', combined = 'cstest', permission = 'concept_chat.demo' }` | /cchattest és /cstest önteszt, selftest_results.md/.json fájlt ír |
| `Config.ChatThemes` | `true` | Más resource-ok chat_theme fájljainak betöltése |
| `Config.TxAdminAnnouncements` | `false` | txAdmin bejelentések a chatben is |
| `Config.Text` | `{}` | A nyelvi fájl egyes szavainak felülírása |
<!-- /config-reference -->

## Gyakori kérdések és hibák

- A chat nem indul, a konzol szerint `Could not find dependency concept_bridge`: hiányzik a bridge, más a mappa neve, vagy hibával állt le. A mappa neve legyen `concept_bridge`, az `ensure concept_bridge` legyen az `ensure chat` felett, és nézd meg a bridge saját hibáit (gyakran hiányzik az ox_lib, az oxmysql vagy a OneSync).
- A konzol szerint egy másik chat nevű resource fut: még az alap chat indul. Vedd ki, és ezt a mappát nevezd `chat`-re.
- Egy script `No such export addMessage in resource chat` hibát dob: a mappa még `concept_chat`. Nevezd át `chat`-re.
- Karakternév helyett a FiveM név látszik: a karakter még nincs betöltve, vagy a bridge nem talált frameworköt. Nézd meg az indulási sorban a `framework:` részt, és a framework induljon a bridge előtt.
- A `/me` kétszer jelenik meg: egy másik script már adja. Hagyd `Config.Commands.me.enabled = false` értéken.
- Az `/editui` nem változtatja a chat színeit: szándékosan, a chatnek saját színei vannak. Az `/editchat`-ben, vagy a `Config.Accent` és a mellette lévő sorokkal állíthatók.
- Az indulási sor meg sem jelenik: `set resources_useSystemChat true` van a `server.cfg`-ben. Írd `false`-ra.
- A `/cchatdemo` szerint nincs jogod: `add_ace group.admin concept_chat.demo allow`, vagy `Config.Demo.permission = false`.
- Frissítés után a konzol `attempt to call a nil value` hibát ír a `client/main.lua`-ban: a szerver még a régi fájllistát használja. A szerver konzolban futtasd a `refresh`, majd az `ensure chat` parancsot, vagy indítsd újra a szervert.
- Qbox-on vagy ESX-en nincs névcímke az üzeneteken: frissíts erre a verzióra. A qbx_chat_theme és az esx_chat_theme stíluslapja maradhat (a betűtípust átírhatja), de az üzenetsort már nem.

## Támogatás és licenc

Támogatás: [Discord](https://discord.com/invite/HPTZzHHwe6). További scriptek: [store.conceptstudio.store](https://store.conceptstudio.store). Kód: MIT. Betűtípusok: SIL OFL 1.1, lásd `THIRD_PARTY_LICENSES.md`.
