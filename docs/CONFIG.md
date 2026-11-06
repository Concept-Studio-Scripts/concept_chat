# Configuration

[README](../README.md) · [Look and editor](THEMES.md) · [Configuration](CONFIG.md) · [For scripts](SCRIPTS.md) · [Troubleshooting](TROUBLESHOOTING.md)

`config.lua` explained. The comments in the file say the same in more detail.

## Config

`config.lua` starts with what most servers change: language, names, theme, style, tabs and `Config.Debug`. Below: position, key, fade, message limit and cooldown, name fallback and format, the optional commands, the demo command, chat_theme loading, txAdmin announcements and single-word text changes.

Languages: `en`, `hu`, `de`, `fr`, `es`, `it`, `pl`, `pt` (set `Config.Locale`). `pt` is Brazilian Portuguese, worded to read naturally in Portugal too where possible.

<!-- config-reference -->

## Names

`Config.Names` picks what shows as the author of a player message: `character` (the character name from concept_bridge: ox_core, Qbox, QBCore or ESX), `player`, `both`, `id` or `anonymous`. `Config.Fallback` is the order to try when the first is missing, and `Config.NameFormat` wraps it, for example `'[{id}] {name}'`. Names are cached per player and refreshed when a character loads.

## Optional commands

`/me`, `/do`, `/ooc` and `/looc` are in `Config.Commands` and off by default, so a server's own versions keep working. Each has a `scope`: `'global'` reaches every player, `'local'` only the players within `distance` metres. `/ooc` is global and `/looc` local out of the box; give `/ooc` `scope = 'local'` if OOC should stay local on your server.

## Config reference

Every setting in `config.lua`. The comments in the file say the same in more detail.

| Key | Default | What it does |
|---|---|---|
| `Config.Locale` | `'en'` | Language (en, hu, de, fr, es, it, pl, pt) |
| `Config.Names` | `'character'` | Name on messages: character, player, both, id, anonymous |
| `Config.Theme` | `'default'` | default, midnight or light |
| `Config.Accent` | `'#0055c4'` | Main colour: bars, tags, the neon line |
| `Config.NameColor` | `'#0055c4'` | Name tag on player messages |
| `Config.CommandColor` | `'#ffbe1e'` | CMD tag while typing a /command |
| `Config.TextColor` | `''` | Message text; '' = the theme's |
| `Config.Scale` | `1.0` | Chat size |
| `Config.Style` | `'classic'` | Message list style: classic, glass, depth, neon, minimal |
| `Config.StyleCommand` | `'chatstyle'` | Command for a player's own style; false = none |
| `Config.Input` | `'classic'` | Input bar: classic, slim, pill |
| `Config.Opacity` | `100` | Strength of style backgrounds, 0 to 100 |
| `Config.EditCommand` | `'editchat'` | Chat editor command; false = no editor |
| `Config.EditPermission` | `'concept_chat.edit'` | ACE that may save editor settings for everyone |
| `Config.PlayerSettings` | `true` | Players keep their own settings; false = server only |
| `Config.Tabs` | `enabled, mouse, ooc, modes` | All, IC and OOC tabs and what counts as OOC |
| `Config.Tabs.routeByTab` | `true` | A plain message in the OOC tab goes out as OOC, in the IC tab as IC |
| `Config.Debug` | `false` | Extra console lines |
| `Config.Position` | `'top-left'` | top-left, middle-left or bottom-left |
| `Config.HudPosition` | `'middle-left'` | Position while concept_hud runs; false = keep Position |
| `Config.Key` | `'t'` | Open key (players can rebind it) |
| `Config.Mode` | `'fade'` | fade, always or hidden |
| `Config.ModeCommand` | `'chatmode'` | Command to switch mode; false = off |
| `Config.FadeSeconds` | `9` | Seconds before new messages fade |
| `Config.MaxMessages` | `100` | Messages kept in the list |
| `Config.CooldownMs` | `600` | Minimum ms between two messages per player (server) |
| `Config.Fallback` | `{ 'rp', 'player' }` | Names tried when the main one is missing |
| `Config.NameFormat` | `'{name}'` | Name template: {name}, {id}, {rp}, {player}, {steam} |
| `Config.Commands` | `me, do, ooc, looc (off)` | Built-in /me /do /ooc /looc with distance and colour |
| `Config.SuggestValues` | `players, items, vehicles, weather` | Value lists the chat suggests for arguments |
| `Config.Suggestions` | `{}` | Help and values for commands without their own |
| `Config.Demo` | `{ command = 'cchatdemo', permission = 'concept_chat.demo' }` | /cchatdemo command and its ACE; false removes it |
| `Config.Selftest` | `{ enabled = true, command = 'cchattest', combined = 'cstest', permission = 'concept_chat.demo' }` | /cchattest and /cstest self-test, writes selftest_results.md/.json |
| `Config.ChatThemes` | `true` | Load chat_theme files other resources declare |
| `Config.TxAdminAnnouncements` | `false` | Also show txAdmin announcements in the chat |
| `Config.Text` | `{}` | Override single words of the language file |
<!-- /config-reference -->

## Console and debug

At start the server console gets one line:

```
[concept_chat] 1.0.0 | running as: chat | framework: qbx_core | names: character | theme: default
```

A warning shows when something will not work the way the config asks, for example character names with no framework running. Errors in another script's message hook or mode print in red with the script's name. `Config.Debug = true` adds a few notes; with it off nothing else is printed. Player messages are printed too, like the default chat does (txAdmin keeps them in its log); `Config.ConsoleLog = false` turns that off.
