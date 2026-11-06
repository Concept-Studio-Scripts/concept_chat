# Concept Chat

Ein kostenloser Chat für FiveM von Concept Studio, der die Standard-Ressource `chat` ersetzt. Scripts für den Standard-Chat laufen weiter: dieselben Events, Exports, Templates, Vorschläge und Modi. Dazu kommen fünf Stile, IC- und OOC-Tabs, Befehlsvorschläge mit ihren Werten und ein Editor im Spiel für den ganzen Look.

![Concept Chat: Befehlswerte, Stile, der /editchat-Editor und der gespeicherte Look](images/preview.jpg)

[English](../README.md) · [Magyar](README.hu.md) · Deutsch · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · [Polski](README.pl.md) · [Português](README.pt.md)

## Was drin ist

- Ersatz für den Standard-Chat: `chat:addMessage`, `chatMessage`, Vorschläge, Templates, Modi und `exports.chat` funktionieren wie bisher
- Fünf Stile (classic, glass, depth, neon, minimal), drei Eingabeleisten und ein Regler für die Hintergrund-Deckkraft
- All-, IC- und OOC-Tabs mit Nachrichtenzähler; im OOC-Tab geschriebene Nachrichten gehen als OOC raus
- Befehlsvorschläge, die beim Tippen ihre Werte zeigen: Spieler, Items, Fahrzeuge, Wetter oder die eigenen des Scripts
- Rollenspielnamen aus dem Framework (ox_core, Qbox, QBCore, ESX über concept_bridge)
- Optionale `/me`, `/do`, `/ooc` und `/looc`, jeweils lokal oder global
- `/editchat`: Farben, Größe, Ausblenden, Zeilen und Breite live, für dich oder den ganzen Server gespeichert
- `/clear`, scrollbarer Verlauf, acht Sprachen

Am besten sieht er mit [concept_ui](https://github.com/Concept-Studio-Scripts/concept_ui) aus, braucht es aber nicht.

## Voraussetzungen

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 oder neuer (kostenlos), vor dem Chat gestartet.
- Optional: concept_ui, concept_hud.

## Installation

1. Sichere den Standard-Ordner `chat` und entferne ihn (oder nimm sein `ensure` aus `server.cfg`).
2. Lege diesen Ordner in `resources` und nenne ihn `chat`.
3. In `server.cfg`:

   ```cfg
   ensure concept_bridge
   ensure chat
   add_ace group.admin concept_chat.demo allow
   add_ace group.admin concept_chat.edit allow
   ```

4. Steht in `server.cfg` `set resources_useSystemChat true`, setze es auf `false`. Mit `true` lädt der Server den eingebauten FiveM-Chat und überspringt den Ordner `chat`.
5. Betritt den Server und tippe `/cchatdemo`.

## Befehle

| Befehl | Wer | Was er tut |
| --- | --- | --- |
| T | alle | Öffnet den Chat. Tab ergänzt, Hoch und Runter holen frühere Nachrichten, Strg+Tab wechselt den Tab |
| `/chatstyle` | alle | Wählt einen Stil: classic, glass, depth, neon, minimal |
| `/chatmode` | alle | Fade, always oder hidden |
| `/clear` | alle | Leert deinen eigenen Chat |
| `/editchat` | alle, `concept_chat.edit` | Der Editor. Für mich speichern, oder für alle mit dem ACE |
| `/cchatdemo` | `concept_chat.demo` | Zeigt, was der Chat kann |
| `/cchattest` | `concept_chat.demo` | Testet alles im Spiel und schreibt einen Bericht |
| `editchat reset` | Serverkonsole | Zurück zu `config.lua` |

## Für Scripts

Scripts für den Standard-Chat brauchen keine Änderung. Ein Vorschlag kann die Werte eines Arguments auflisten; der Standard-Chat ignoriert das zusätzliche Feld, es kann also immer mitgeschickt werden:

```lua
TriggerClientEvent('chat:addMessage', -1, { color = { 255, 80, 80 }, args = { 'SERVER', 'Restart in 5 minutes' } })

TriggerEvent('chat:addSuggestion', '/garage', 'Open a garage', {
    { name = 'where', help = 'Which garage', options = { 'legion', 'pier', { value = 'airport', label = 'Airport' } } },
})
```

Alle Events, Exports und Hooks (Englisch): [SCRIPTS.md](SCRIPTS.md).

## Dokumentation

Die ausführliche Beschreibung ist auf Englisch: [Look und Editor](THEMES.md) · [Konfiguration](CONFIG.md) · [Für Scripts](SCRIPTS.md) · [Fehlerbehebung](TROUBLESHOOTING.md).

## Support

Von Concept Studio. Weitere Scripts: [store.conceptstudio.store](https://store.conceptstudio.store). Fragen und Updates: [Discord](https://discord.com/invite/HPTZzHHwe6).

## Lizenz

Kostenlos und Open Source, MIT. Eine eigene Umsetzung: kein Code des Standard-Chats, nur dieselben öffentlichen Events und Exports. Schriften: SIL OFL 1.1, siehe `THIRD_PARTY_LICENSES.md`.
