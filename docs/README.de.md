# concept_chat, deutsche Anleitung

[English README](../README.md) | Die Liste der Events und Exports steht nur in der englischen README.

Ein Chat für FiveM, der die Standard-Resource `chat` ersetzt. Scripts für den Standard-Chat laufen ohne Änderung weiter: dieselben Events, Exports, Templates, Vorschläge und Modi. Eine eigene Umsetzung, ohne Code aus dem Standard-Chat.

## Voraussetzungen

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 oder neuer, vor dem Chat gestartet. Das Manifest führt sie als Dependency, ohne sie startet der Chat nicht.
- Was die Bridge braucht: Server-Artifacts 6116 oder neuer, OneSync, ox_lib und oxmysql (ab Bridge 1.1.0).
- Ein Framework ist optional. Ohne Framework zeigt `Config.Names = 'character'` den nächsten Eintrag aus `Config.Fallback`.
- Optional: concept_ui, concept_hud (Position).

## Installation

1. Den Standard-Chat entfernen: Ordner löschen oder stoppen.
2. concept_bridge und ihre Voraussetzungen installieren.
3. Diesen Ordner nach `resources` legen und in `chat` umbenennen.
4. Reihenfolge in der `server.cfg`:

   ```cfg
   ensure oxmysql
   ensure ox_lib
   # hier Framework und Inventar
   ensure concept_bridge
   ensure chat
   add_ace group.admin concept_chat.demo allow
   add_ace group.admin concept_chat.edit allow
   ```

5. Steht in der `server.cfg` `set resources_useSystemChat true`, auf `false` setzen. Mit `true` lädt der Server den in FiveM eingebauten Chat.
6. Im Spiel: `/cchatdemo` zeigt alles, `/cchattest` (mit concept_ui `/cstest`) testet alles und schreibt `selftest_results.md`.

Der Ordner darf auch `concept_chat` heißen. Dann deckt `provide 'chat'` Resources mit `dependency 'chat'` ab, aber `exports.chat:*` geht nur mit dem Ordnernamen `chat`.

## Konfiguration

Oben in der `config.lua`: `Config.Locale` (en, hu, de, es, fr, it, pl, pt), `Config.Names` (`character`, `player`, `both`, `id`, `anonymous`), `Config.Theme`, `Config.Accent`, `Config.NameColor`, `Config.CommandColor`, `Config.TextColor`, `Config.Scale`, `Config.Debug`. Darunter: Position, Taste, Ausblenden, Nachrichtenlimit und Cooldown, `Config.Fallback` und `Config.NameFormat` (zum Beispiel `'[{id}] {name}'`), die Befehle `/me`, `/do`, `/ooc`, `/looc` (standardmäßig aus), Befehlsvorschläge (`Config.Suggestions`, `Config.SuggestValues`), chat_theme und txAdmin-Ankündigungen. Ob OOC global oder lokal ist, stellt `scope` in `Config.Commands` ein: `'global'` erreicht alle, `'local'` nur Spieler in der Nähe (innerhalb von `distance` Metern). `/clear` leert den eigenen Chat (`Config.ClearCommand`). Spielernachrichten landen wie beim Standard-Chat auch in der Serverkonsole; `Config.ConsoleLog = false` schaltet das ab.

## Stil, Tabs und Editor

Die Nachrichtenliste gibt es in fünf Stilen: `classic`, `glass`, `depth`, `neon`, `minimal` (`Config.Style`), Spieler wechseln mit `/chatstyle`. `Config.Tabs` setzt die Tabs Alle / IC / OOC über die Nachrichten, Strg+Tab wechselt. `Config.Input` wählt die Eingabeleiste (`classic`, `slim`, `pill`), `Config.Opacity` die Stärke des Hintergrunds (0 = kein Panel). `/editchat` stellt alles live ein: "Für mich speichern" gilt nur für den Spieler, "Für alle speichern" braucht die ACE `concept_chat.edit` (`chat_settings.json`, `editchat reset` in der Konsole setzt zurück). Scrollen: Mausrad oder Bild hoch / Bild runter.

## Concept Bridge

Charakternamen kommen aus dem `Framework`-Modul der Bridge, die `item`-Vorschläge aus ihrem `Inventory`-Modul. So läuft jedes Framework und Inventar, das die Bridge kennt. Die Startzeile zeigt, welches Framework die Bridge gefunden hat. `dependency` in FiveM prüft keine Versionen, nimm also Bridge 1.0.0 oder neuer. Bei ESX kommt der Name aus `firstName` und `lastName`; speichert dein ESX ihn woanders, zeigt der Chat den nächsten Namen aus `Config.Fallback`.

## Kompatibilität

Alle Events und Exports des Standard-Chats (`chat:addMessage`, `chatMessage`, `chat:addSuggestion`, `chat:addTemplate`, `chat:clear`, `addMessage`, `registerMessageHook`, `registerMode` und die übrigen), `provide 'chat'`, `chat_theme`-Themes. ox_core, Qbox, QBCore, ESX oder ohne Framework, mit oder ohne concept_ui.

<!-- config-reference -->
## Konfigurationsübersicht

Jede Einstellung in `config.lua`. Die Kommentare in der Datei erklären sie genauer.

| Schlüssel | Standard | Wirkung |
|---|---|---|
| `Config.Locale` | `'en'` | Sprache (en, hu, de, fr, es, it, pl, pt) |
| `Config.Names` | `'character'` | Name an Nachrichten: character, player, both, id, anonymous |
| `Config.Theme` | `'default'` | default, midnight oder light |
| `Config.Accent` | `'#0055c4'` | Hauptfarbe: Leisten, Tags, die Neonlinie |
| `Config.NameColor` | `'#0055c4'` | Namensschild bei Spielernachrichten |
| `Config.CommandColor` | `'#ffbe1e'` | CMD-Tag beim Tippen eines /Befehls |
| `Config.TextColor` | `''` | Nachrichtentext; '' = vom Theme |
| `Config.Scale` | `1.0` | Chatgröße |
| `Config.Style` | `'classic'` | Stil der Liste: classic, glass, depth, neon, minimal |
| `Config.StyleCommand` | `'chatstyle'` | Befehl für den eigenen Stil; false = keiner |
| `Config.Input` | `'classic'` | Eingabeleiste: classic, slim, pill |
| `Config.Opacity` | `100` | Stärke der Hintergründe, 0 bis 100 |
| `Config.EditCommand` | `'editchat'` | Befehl des Chat-Editors; false = kein Editor |
| `Config.EditPermission` | `'concept_chat.edit'` | ACE, die Editor-Werte für alle speichern darf |
| `Config.PlayerSettings` | `true` | Spieler behalten eigene Werte; false = nur Server |
| `Config.Tabs` | `enabled, mouse, ooc, modes` | Tabs All, IC, OOC und was als OOC gilt |
| `Config.Tabs.routeByTab` | `true` | Eine normale Nachricht im OOC-Tab geht als OOC raus, im IC-Tab als IC |
| `Config.Debug` | `false` | Mehr Konsolenzeilen |
| `Config.Position` | `'top-left'` | top-left, middle-left oder bottom-left |
| `Config.HudPosition` | `'middle-left'` | Position mit concept_hud; false = Position behalten |
| `Config.Key` | `'t'` | Taste zum Öffnen (neu belegbar) |
| `Config.Mode` | `'fade'` | fade, always oder hidden |
| `Config.ModeCommand` | `'chatmode'` | Befehl zum Moduswechsel; false = aus |
| `Config.FadeSeconds` | `9` | Sekunden bis zum Ausblenden |
| `Config.MaxMessages` | `100` | Gespeicherte Nachrichten |
| `Config.CooldownMs` | `600` | Mindest-ms zwischen zwei Nachrichten (Server) |
| `Config.Fallback` | `{ 'rp', 'player' }` | Ersatznamen, wenn der Hauptname fehlt |
| `Config.NameFormat` | `'{name}'` | Namensvorlage: {name}, {id}, {rp}, {player}, {steam} |
| `Config.Commands` | `me, do, ooc, looc (off)` | Eingebaute /me /do /ooc /looc mit Distanz und Farbe |
| `Config.SuggestValues` | `players, items, vehicles, weather` | Wertelisten, die der Chat vorschlägt |
| `Config.Suggestions` | `{}` | Hilfe und Werte für Befehle ohne eigene |
| `Config.Demo` | `{ command = 'cchatdemo', permission = 'concept_chat.demo' }` | /cchatdemo-Befehl und ACE; false entfernt ihn |
| `Config.Selftest` | `{ enabled = true, command = 'cchattest', combined = 'cstest', permission = 'concept_chat.demo' }` | /cchattest- und /cstest-Selbsttest, schreibt selftest_results.md/.json |
| `Config.ChatThemes` | `true` | chat_theme-Dateien anderer Ressourcen laden |
| `Config.TxAdminAnnouncements` | `false` | txAdmin-Ansagen auch im Chat |
| `Config.Text` | `{}` | Einzelne Wörter der Sprachdatei ändern |
<!-- /config-reference -->

## FAQ und Fehlerbehebung

- Der Chat startet nicht, die Konsole meldet `Could not find dependency concept_bridge`: Die Bridge fehlt, heißt anders oder ist mit einem Fehler gestoppt. Ordner `concept_bridge` nennen, `ensure concept_bridge` über `ensure chat` setzen und die Fehler der Bridge prüfen (oft fehlen ox_lib, oxmysql oder OneSync).
- Die Konsole meldet, dass eine andere Resource namens chat läuft: Der Standard-Chat startet noch. Entfernen und diesen Ordner `chat` nennen.
- Ein Script meldet `No such export addMessage in resource chat`: Der Ordner heißt noch `concept_chat`. In `chat` umbenennen.
- Statt des Charakternamens steht der FiveM-Name da: Der Charakter ist noch nicht geladen oder die Bridge hat kein Framework gefunden. `framework:` in der Startzeile prüfen und das Framework vor der Bridge starten.
- `/me` erscheint doppelt: Ein anderes Script hat es schon. `Config.Commands.me.enabled = false` lassen.
- `/editui` ändert die Chatfarben nicht: Absicht, der Chat hat eigene. Sie stehen in `/editchat` oder bei `Config.Accent` und den Zeilen daneben.
- Die Startzeile erscheint nie: `set resources_useSystemChat true` steht in der `server.cfg`. Auf `false` setzen.
- `/cchatdemo` sagt kein Zugriff: `add_ace group.admin concept_chat.demo allow` oder `Config.Demo.permission = false`.
- Nach einem Update meldet die Konsole `attempt to call a nil value` in `client/main.lua`: Der Server nutzt noch die alte Dateiliste. In der Serverkonsole `refresh` und danach `ensure chat` ausführen oder den Server neu starten.
- Auf Qbox oder ESX fehlt das Namensschild an den Nachrichten: Auf diese Version aktualisieren. qbx_chat_theme und esx_chat_theme dürfen ihr Stylesheet behalten (es kann die Schrift ändern), die Nachrichtenzeile aber nicht mehr.

## Support und Lizenz

Support: [Discord](https://discord.com/invite/HPTZzHHwe6). Weitere Scripts: [store.conceptstudio.store](https://store.conceptstudio.store). Code: MIT. Schriften: SIL OFL 1.1, siehe `THIRD_PARTY_LICENSES.md`.
