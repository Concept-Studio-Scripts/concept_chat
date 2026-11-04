# concept_chat, instrukcja po polsku

[English README](../README.md) | Lista eventów i exportów jest tylko w angielskim README.

Czat do FiveM, który zastępuje domyślny zasób `chat`. Skrypty napisane pod domyślny czat działają bez zmian: te same eventy, exporty, szablony, podpowiedzi i tryby. To niezależna implementacja, bez kodu z domyślnego czatu.

## Wymagania

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) w wersji 1.0.0 lub nowszej, uruchomiony przed czatem. Manifest podaje go jako zależność, bez niego czat się nie uruchomi.
- Czego potrzebuje bridge: artifacts serwera 6116 lub nowsze, OneSync, ox_lib i oxmysql (od bridge 1.1.0).
- Framework nie jest wymagany. Bez frameworka `Config.Names = 'character'` pokazuje następną pozycję z `Config.Fallback`.
- Opcjonalne: concept_ui, concept_hud (pozycja).

## Instalacja

1. Usuń domyślny czat: skasuj jego folder albo go zatrzymaj.
2. Zainstaluj concept_bridge i jego zależności.
3. Wgraj ten folder do `resources` i zmień jego nazwę na `chat`.
4. Kolejność w `server.cfg`:

   ```cfg
   ensure oxmysql
   ensure ox_lib
   # tutaj framework i ekwipunek
   ensure concept_bridge
   ensure chat
   add_ace group.admin concept_chat.demo allow
   add_ace group.admin concept_chat.edit allow
   ```

5. Jeśli w `server.cfg` jest `set resources_useSystemChat true`, zmień na `false`. Przy `true` serwer ładuje czat wbudowany w FiveM.
6. W grze: `/cchatdemo` pokazuje wszystko, `/cchattest` (z concept_ui `/cstest`) testuje wszystko i zapisuje `selftest_results.md`.

Folder może też nazywać się `concept_chat`. Wtedy `provide 'chat'` obsługuje zasoby z `dependency 'chat'`, ale `exports.chat:*` działa tylko z folderem o nazwie `chat`.

## Konfiguracja

Na początku `config.lua`: `Config.Locale` (en, hu, de, es, fr, it, pl, pt), `Config.Names` (`character`, `player`, `both`, `id`, `anonymous`), `Config.Theme`, `Config.Accent`, `Config.NameColor`, `Config.CommandColor`, `Config.TextColor`, `Config.Scale`, `Config.Debug`. Niżej: pozycja, klawisz, wygaszanie, limit wiadomości i cooldown, `Config.Fallback` i `Config.NameFormat` (na przykład `'[{id}] {name}'`), komendy `/me`, `/do`, `/ooc`, `/looc` (domyślnie wyłączone), podpowiedzi komend (`Config.Suggestions`, `Config.SuggestValues`), chat_theme i ogłoszenia txAdmin. Czy OOC jest globalny czy lokalny, ustawia `scope` w `Config.Commands`: `'global'` trafia do wszystkich, `'local'` tylko do graczy w pobliżu (w promieniu `distance` metrów). `/clear` czyści własny czat (`Config.ClearCommand`). Wiadomości graczy trafiają też do konsoli serwera, jak w domyślnym czacie; `Config.ConsoleLog = false` to wyłącza.

## Styl, karty i edytor

Lista wiadomości ma pięć stylów: `classic`, `glass`, `depth`, `neon`, `minimal` (`Config.Style`); gracz zmienia go komendą `/chatstyle`. `Config.Tabs` dodaje karty Wszystko / IC / OOC nad wiadomościami, Ctrl+Tab przełącza. `Config.Input` wybiera pasek wpisywania (`classic`, `slim`, `pill`), a `Config.Opacity` siłę tła (0 = bez panelu). `/editchat` ustawia wszystko na żywo: "Zapisz dla mnie" działa tylko dla gracza, "Zapisz dla wszystkich" wymaga ACE `concept_chat.edit` (`chat_settings.json`; `editchat reset` w konsoli przywraca config.lua). Przewijanie: kółko myszy lub PageUp / PageDown.

## Concept Bridge

Nazwy postaci pochodzą z modułu `Framework` bridge, a podpowiedzi `item` z jego modułu `Inventory`, więc działa każdy framework i ekwipunek obsługiwany przez bridge. Linia startowa pokazuje, jaki framework znalazł bridge. `dependency` w FiveM nie sprawdza wersji, więc użyj bridge 1.0.0 lub nowszego. Przy ESX nazwa pochodzi z `firstName` i `lastName`; jeśli twój ESX trzyma ją gdzie indziej, czat pokaże następną nazwę z `Config.Fallback`.

## Kompatybilność

Wszystkie eventy i exporty domyślnego czatu (`chat:addMessage`, `chatMessage`, `chat:addSuggestion`, `chat:addTemplate`, `chat:clear`, `addMessage`, `registerMessageHook`, `registerMode` i pozostałe), `provide 'chat'` oraz motywy `chat_theme`. ox_core, Qbox, QBCore, ESX albo bez frameworka, z concept_ui lub bez.

<!-- config-reference -->
## Opis konfiguracji

Każde ustawienie z `config.lua`. Komentarze w pliku opisują je dokładniej.

| Klucz | Domyślnie | Co robi |
|---|---|---|
| `Config.Locale` | `'en'` | Język (en, hu, de, fr, es, it, pl, pt) |
| `Config.Names` | `'character'` | Nazwa przy wiadomościach: character, player, both, id, anonymous |
| `Config.Theme` | `'default'` | default, midnight lub light |
| `Config.Accent` | `'#0055c4'` | Główny kolor: paski, etykiety, linia neon |
| `Config.NameColor` | `'#0055c4'` | Etykieta nazwy gracza |
| `Config.CommandColor` | `'#ffbe1e'` | Etykieta CMD przy wpisywaniu /komendy |
| `Config.TextColor` | `''` | Tekst wiadomości; '' = z motywu |
| `Config.Scale` | `1.0` | Rozmiar czatu |
| `Config.Style` | `'classic'` | Styl listy: classic, glass, depth, neon, minimal |
| `Config.StyleCommand` | `'chatstyle'` | Komenda własnego stylu; false = brak |
| `Config.Input` | `'classic'` | Pasek wpisywania: classic, slim, pill |
| `Config.Opacity` | `100` | Siła teł, 0 do 100 |
| `Config.EditCommand` | `'editchat'` | Komenda edytora; false = brak |
| `Config.EditPermission` | `'concept_chat.edit'` | ACE zapisujące ustawienia dla wszystkich |
| `Config.PlayerSettings` | `true` | Własne ustawienia graczy; false = tylko serwer |
| `Config.Tabs` | `enabled, mouse, ooc, modes` | Karty All, IC, OOC i co jest OOC |
| `Config.Tabs.routeByTab` | `true` | Zwykła wiadomość w karcie OOC idzie jako OOC, w IC jako IC |
| `Config.Debug` | `false` | Więcej linii w konsoli |
| `Config.Position` | `'top-left'` | top-left, middle-left lub bottom-left |
| `Config.HudPosition` | `'middle-left'` | Pozycja z concept_hud; false = zostaw Position |
| `Config.Key` | `'t'` | Klawisz otwierania (do zmiany) |
| `Config.Mode` | `'fade'` | fade, always lub hidden |
| `Config.ModeCommand` | `'chatmode'` | Komenda zmiany trybu; false = wył |
| `Config.FadeSeconds` | `9` | Sekundy do zaniknięcia |
| `Config.MaxMessages` | `100` | Liczba trzymanych wiadomości |
| `Config.CooldownMs` | `600` | Minimum ms między wiadomościami (serwer) |
| `Config.Fallback` | `{ 'rp', 'player' }` | Zapasowe nazwy, gdy brak głównej |
| `Config.NameFormat` | `'{name}'` | Szablon: {name}, {id}, {rp}, {player}, {steam} |
| `Config.Commands` | `me, do, ooc, looc (off)` | Wbudowane /me /do /ooc /looc z dystansem i kolorem |
| `Config.SuggestValues` | `players, items, vehicles, weather` | Listy wartości podpowiadane przez czat |
| `Config.Suggestions` | `{}` | Pomoc i wartości dla komend bez opisu |
| `Config.Demo` | `{ command = 'cchatdemo', permission = 'concept_chat.demo' }` | Komenda /cchatdemo i ACE; false ją usuwa |
| `Config.Selftest` | `{ enabled = true, command = 'cchattest', combined = 'cstest', permission = 'concept_chat.demo' }` | Autotest /cchattest i /cstest, zapisuje selftest_results.md/.json |
| `Config.ChatThemes` | `true` | Ładuj chat_theme innych zasobów |
| `Config.TxAdminAnnouncements` | `false` | Ogłoszenia txAdmin także w czacie |
| `Config.Text` | `{}` | Zmiana słów z pliku językowego |
<!-- /config-reference -->

## FAQ i rozwiązywanie problemów

- Czat się nie uruchamia, a konsola pisze `Could not find dependency concept_bridge`: brakuje bridge, jego folder ma inną nazwę albo zatrzymał się z błędem. Nazwij folder `concept_bridge`, daj `ensure concept_bridge` nad `ensure chat` i sprawdź błędy bridge (często brakuje ox_lib, oxmysql albo OneSync).
- Konsola pisze, że działa inny zasób o nazwie chat: nadal startuje domyślny czat. Usuń go i nazwij ten folder `chat`.
- Skrypt zgłasza `No such export addMessage in resource chat`: folder nadal nazywa się `concept_chat`. Zmień nazwę na `chat`.
- Zamiast nazwy postaci widać nick z FiveM: postać nie jest jeszcze załadowana albo bridge nie znalazł frameworka. Sprawdź `framework:` w linii startowej i uruchom framework przed bridge.
- `/me` pokazuje się dwa razy: inny skrypt już go ma. Zostaw `Config.Commands.me.enabled = false`.
- `/editui` nie zmienia kolorów czatu: celowo, czat ma własne. Ustawia się je w `/editchat` albo w `Config.Accent` i liniach obok.
- Linia startowa się nie pojawia: w `server.cfg` jest `set resources_useSystemChat true`. Ustaw `false`.
- `/cchatdemo` mówi, że nie masz dostępu: `add_ace group.admin concept_chat.demo allow` albo `Config.Demo.permission = false`.
- Po aktualizacji konsola pokazuje `attempt to call a nil value` w `client/main.lua`: serwer nadal używa starej listy plików. Wpisz w konsoli serwera `refresh`, a potem `ensure chat`, albo zrestartuj serwer.
- Na Qbox lub ESX wiadomości nie mają etykiety z nazwą: zaktualizuj do tej wersji. qbx_chat_theme i esx_chat_theme mogą zostawić swój arkusz stylów (może zmienić czcionkę), ale już nie wiersz wiadomości.

## Wsparcie i licencja

Wsparcie: [Discord](https://discord.com/invite/HPTZzHHwe6). Więcej skryptów: [store.conceptstudio.store](https://store.conceptstudio.store). Kod: MIT. Czcionki: SIL OFL 1.1, zobacz `THIRD_PARTY_LICENSES.md`.
