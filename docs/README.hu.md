# Concept Chat

Ingyenes chat FiveM-re a Concept Studiotól, ami az alap `chat` resource helyére lép. Az alap chatre írt scriptek változtatás nélkül működnek: ugyanazok az események, exportok, template-ek, javaslatok és módok. Ezen felül öt stílus, IC és OOC fülek, gépelés közben értékeket mutató parancsjavaslatok és játékon belüli szerkesztő a teljes kinézethez.

![Concept Chat: parancs értékek, stílusok, a /editchat szerkesztő és a mentett kinézet](images/preview.jpg)

[English](../README.md) · Magyar · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · [Polski](README.pl.md) · [Português](README.pt.md)

## Mi van benne

- Az alap chat helyére tehető: a `chat:addMessage`, `chatMessage`, javaslatok, template-ek, módok és az `exports.chat` ugyanúgy működnek
- Öt stílus (classic, glass, depth, neon, minimal), három beviteli sáv és háttér átlátszóság csúszka
- All, IC és OOC fülek üzenetszámmal; az OOC fülön írt üzenet OOC-ként megy ki
- Parancsjavaslatok, amik gépelés közben mutatják az értékeket: játékosok, itemek, járművek, időjárás, vagy a script sajátjai
- Karakternevek a frameworkből (ox_core, Qbox, QBCore, ESX a concept_bridge-en át)
- Opcionális `/me`, `/do`, `/ooc` és `/looc`, mindegyik lehet helyi vagy globális
- `/editchat`: színek, méret, eltűnés, sorok és szélesség élőben, mentés magadnak vagy az egész szervernek
- `/clear`, görgethető előzmények, nyolc nyelv

A [concept_ui](https://github.com/Concept-Studio-Scripts/concept_ui) mellett mutat a legjobban, de nem kell hozzá.

## Követelmények

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 vagy újabb (ingyenes), a chat előtt elindítva.
- Opcionális: concept_ui, concept_hud.

## Telepítés

1. Mentsd el az alap `chat` mappát és töröld (vagy vedd ki az `ensure`-jét a `server.cfg`-ből).
2. Tedd ezt a mappát a `resources`-ba, `chat` néven.
3. A `server.cfg`-be:

   ```cfg
   ensure concept_bridge
   ensure chat
   add_ace group.admin concept_chat.demo allow
   add_ace group.admin concept_chat.edit allow
   ```

4. Ha a `server.cfg`-ben `set resources_useSystemChat true` van, állítsd `false`-ra. `true` mellett a szerver a FiveM beépített chatjét tölti be, és kihagyja a `chat` mappát.
5. Lépj be, és írd be: `/cchatdemo`.

## Parancsok

| Parancs | Ki | Mit csinál |
| --- | --- | --- |
| T | mindenki | Megnyitja a chatet. Tab kiegészít, Fel és Le visszahozza a korábbi üzeneteket, Ctrl+Tab fület vált |
| `/chatstyle` | mindenki | Stílus választás: classic, glass, depth, neon, minimal |
| `/chatmode` | mindenki | Fade, always vagy hidden |
| `/clear` | mindenki | Kiüríti a saját chatedet |
| `/editchat` | mindenki, `concept_chat.edit` | A szerkesztő. Mentés magamnak, vagy mindenkinek a joggal |
| `/cchatdemo` | `concept_chat.demo` | Megmutatja, mit tud a chat |
| `/cchattest` | `concept_chat.demo` | Mindent tesztel játékban és jelentést ír |
| `editchat reset` | szerver konzol | Vissza a `config.lua`-hoz |

## Scriptekhez

Az alap chatre írt scripteken semmit nem kell változtatni. Egy javaslat felsorolhatja egy argumentum értékeit; az alap chat figyelmen kívül hagyja ezt a mezőt, így bármelyikkel nyugodtan küldhető:

```lua
TriggerClientEvent('chat:addMessage', -1, { color = { 255, 80, 80 }, args = { 'SERVER', 'Restart in 5 minutes' } })

TriggerEvent('chat:addSuggestion', '/garage', 'Open a garage', {
    { name = 'where', help = 'Which garage', options = { 'legion', 'pier', { value = 'airport', label = 'Airport' } } },
})
```

Minden esemény, export és hook (angolul): [SCRIPTS.md](SCRIPTS.md).

## Dokumentáció

A részletes leírás angolul van: [Kinézet és szerkesztő](THEMES.md) · [Beállítások](CONFIG.md) · [Scriptekhez](SCRIPTS.md) · [Hibaelhárítás](TROUBLESHOOTING.md).

## Támogatás

A Concept Studio készítette. További scriptek: [store.conceptstudio.store](https://store.conceptstudio.store). Kérdések és frissítések: [Discord](https://discord.com/invite/HPTZzHHwe6).

## Licenc

Ingyenes és nyílt forráskódú, MIT. Saját megvalósítás: az alap chat kódjából semmit nem használ, csak a nyilvános eseményei és exportjai ugyanazok. Betűtípusok: SIL OFL 1.1, lásd `THIRD_PARTY_LICENSES.md`.
