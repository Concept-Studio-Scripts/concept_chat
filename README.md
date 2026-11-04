# concept_chat

A chat for FiveM that takes the place of the default `chat` resource. Scripts written for the default chat keep working: the same events, exports, templates, suggestions and modes.

This is an independent implementation. It shares no code with the default chat resource; only the public events and exports are the same, so other scripts can talk to it.

Needs [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) (free, 1.0.0 or newer) for character names and item suggestions. Works with or without concept_ui and concept_hud, on ox_core, Qbox, QBCore, ESX or no framework.

Docs in other languages: [Magyar](docs/README.hu.md), [Deutsch](docs/README.de.md), [Español](docs/README.es.md), [Français](docs/README.fr.md), [Italiano](docs/README.it.md), [Polski](docs/README.pl.md), [Português](docs/README.pt.md). The list of events and exports is in English only.

## Quick start

1. Take `ensure chat` out of `server.cfg` (or stop the default chat).
2. Install [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) (it needs ox_lib and oxmysql).
3. Put this folder in `resources` and rename it to `chat`.
4. Add, after the bridge:

   ```cfg
   ensure oxmysql
   ensure ox_lib
   # your framework and inventory here
   ensure concept_bridge
   ensure chat
   add_ace group.admin concept_chat.demo allow
   ```

5. Join and type `/cchatdemo`.
   To test everything, type `/cchattest` (or `/cstest` with concept_ui) and send back `selftest_results.md` from this folder.
6. With concept_ui on the server the chat takes its theme by itself. Start concept_ui before or after, it does not matter.

## Requirements

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 or newer, started before the chat. The manifest lists it as a dependency, so the chat does not start without it.
- What the bridge needs: server artifacts 6116 or newer, OneSync, ox_lib and oxmysql (bridge 1.1.0 and newer).
- A framework is optional. Without one, `Config.Names = 'character'` falls back to the next entry in `Config.Fallback`.
- Optional: concept_ui (shared theme), concept_hud (position).

## Install

1. Remove or stop the default `chat` from `server.cfg`.
2. Install concept_bridge and `ensure concept_bridge` above the chat.
3. Put this folder in `resources` and name it `chat`, then `ensure chat`.
4. If `server.cfg` has `set resources_useSystemChat true`, set it to `false`. With `true` the server loads the chat built into FiveM and skips the `chat` folder.

You can also keep the folder name `concept_chat`. `provide 'chat'` then covers resources with `dependency 'chat'`, but `exports.chat:*` calls only work when the folder is called `chat`. If the default chat still runs next to it, concept_chat stays off and says so in the console.

## What other scripts can use

Client events: `chat:addMessage`, `chatMessage`, `chat:addSuggestion`, `chat:addSuggestions`, `chat:removeSuggestion`, `chat:addTemplate`, `chat:clear`, `chat:addMode`, `chat:removeMode`.

Server events: `chatMessage` (call `CancelEvent()` to stop a message), `_chat:messageEntered`, `chat:init`.

Client exports: `addMessage`, `addSuggestion`, `removeSuggestion`, `addTemplate`, `ClearChat`, `IsChatOpen`, `CloseChat`, `SetChatMode`, `GetChatMode`, `SetChatStyle`, `GetChatStyle`, `SetHidden`.

Server exports: `addMessage`, `registerMessageHook`, `registerMode`, `unregisterMode`.

```lua
TriggerClientEvent('chat:addMessage', -1, { color = { 255, 80, 80 }, args = { 'SERVER', 'Restart in 5 minutes' } })

exports.chat:registerMode({ name = 'staff', displayName = 'Staff', color = '#e04a4a', seObject = 'group.admin' })
```

Messages support colour codes `^0` to `^9`, `^*` bold, `^_` underline, `^~` strikethrough, `^r` reset, `multiline`, `template`, `templateId` and `params`. Text in `args` is always escaped; only templates are HTML.

## Command suggestions

Typing `/` lists the commands the player may use. Arguments come from `chat:addSuggestion`, and an argument can also list the values it takes. The chat shows them below the command while that argument is typed and filters them by what is typed so far. Tab or a click fills one in, Up and Down pick one.

```lua
TriggerEvent('chat:addSuggestion', '/fhfake', 'Counterfeit places: list, or place one', {
    { name = 'spot', help = 'Which place', options = { 'dealer', 'workshop', { value = 'fence', label = 'The fence' } } },
})
```

`options` is ignored by the default chat, so a script can send it either way. An argument named `on|off` gets `on` and `off` as its values without `options`.

Most commands never say which values they take, so the chat also works them out by itself (`Config.SuggestValues`):

- an argument named `target`, `player` or `playerId`, an ox_lib `playerId` argument, or an `id` whose help says player: the online players, id and name
- `item`: the server's items, from concept_bridge, so any inventory the bridge supports
- `model`, `vehicle` or `car`: the game's vehicle models
- `weather`: the weather types
- choices written in the help, like `on | off` or `poly, box, sphere`

A plain `RegisterCommand` sends nothing about its arguments. Describe those commands in `Config.Suggestions` in `config.lua`. When a script does describe its command, its own text wins and the table only fills the gaps, such as the values of an argument.

`chat_theme` metadata from other resources is read too, so existing chat themes load their stylesheet and templates (`Config.ChatThemes`). Their `default`, `defaultAlt` and `print` templates are left out, so a theme like qbx_chat_theme or esx_chat_theme cannot replace the normal message row and its name tag.

## Names

`Config.Names` picks what shows as the author of a player message: `character` (the character name from concept_bridge: ox_core, Qbox, QBCore or ESX), `player`, `both`, `id` or `anonymous`. `Config.Fallback` is the order to try when the first is missing, and `Config.NameFormat` wraps it, for example `'[{id}] {name}'`. Names are cached per player and refreshed when a character loads.

## Concept Bridge

The chat needs [Concept Bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 or newer. Start it before the chat (`ensure concept_bridge` above `ensure chat`).

- Character names come from the bridge's `Framework` module, so every framework the bridge supports works with `Config.Names = 'character'`.
- The `item` suggestions come from the bridge's `Inventory` module, so they list the items of whatever inventory the bridge uses.
- The startup line shows the framework the bridge found.

FiveM cannot check versions in `dependency`, so an older bridge is not caught at start. Use 1.0.0 or newer. With ESX the name comes from the `firstName` and `lastName` the bridge reads; if your ESX keeps names elsewhere, the chat shows the next name in `Config.Fallback`.

## Optional commands

`/me`, `/do`, `/ooc` and `/looc` are in `Config.Commands` and off by default, so a server's own versions keep working. Each has a `scope`: `'global'` reaches every player, `'local'` only the players within `distance` metres. `/ooc` is global and `/looc` local out of the box; give `/ooc` `scope = 'local'` if OOC should stay local on your server.

## Theme

The chat uses the same theme names and values as concept_ui. While concept_ui runs, the chat follows its look, also changes made with `/editui`. Without it, or with `Config.FollowUiTheme = false`, `Config.Theme`, `Config.Accent` and `Config.Scale` apply. The full list is in [docs/THEMES.md](docs/THEMES.md).

## Style and tabs

The theme sets the colours, the style sets how the message list looks. `Config.Style` is the server default: `classic` (the rows as before), `glass` (frosted panel, the blur costs a few frames on weak PCs), `depth` (older rows on top shrink and soften), `neon` (one dark panel with a glowing line in the main colour) or `minimal` (no boxes, a dotted top edge). Players change it with `/chatstyle` or `/chatstyle neon` (saved per player), or in `/editchat`. `Config.StyleCommand = false` removes the command. The style does not depend on concept_ui and works with every theme.

`Config.Tabs` puts All, IC and OOC tabs above the messages while the chat is open, each with its message count. A message is OOC when its name or text starts with a word in `Config.Tabs.ooc` (`OOC`, `LOOC`, `((` by default, so `/ooc` and `/looc` from `Config.Commands` land there), or when it was sent in a chat mode listed in `Config.Tabs.modes`. Everything else, server lines too, is IC. Ctrl+Tab, or Tab while the box is empty, goes to the next tab. With `Config.Tabs.mouse = true` the cursor shows while the chat is open and the tabs can be clicked. `enabled = false` removes the bar.

## Input bar and background

`Config.Input` picks the input bar: `classic` (the original bar with the slanted tag), `slim` (thin bar with an underline) or `pill` (round bar with a soft glow). It works with every style and with tabs. `Config.Opacity` (0 to 100, default 100) scales how strong the backgrounds of the message list and the input bar are. 100 is the normal look, lower values let the game show through. 0 removes the panel completely (also neon's dark box and the glass blur), only the text, the tags and the accent line stay. Players can change both in `/editchat` (Input bar and Background) and see it live.

## Chat editor

`/editchat` opens a panel on the right, like concept_ui's `/editui`. It sets the style, the message mode, the place, tabs (on or off, which ones, clickable or not), size, fade time, rows and width. Every change shows on the chat at once, with a few sample lines. Esc or Cancel drops the changes, Reset goes back to the server's defaults (for admins, to config.lua).

- Save for me: kept on the player's PC (KVP), only for them. `/chatmode` and `/chatstyle` change the same settings.
- Save for everyone: admins only. Written to `chat_settings.json` in the resource folder and sent to every player at once. Players who saved their own settings keep theirs.

Admins have the `concept_chat.edit` ACE (`add_ace group.admin concept_chat.edit allow`). `editchat reset` in the server console goes back to config.lua. `Config.EditCommand = false` removes the editor, `Config.PlayerSettings = false` lets only the server's settings count.

## Players

T opens the chat (rebind under Settings, Key Bindings, FiveM). Tab completes a command or switches mode, Up and Down bring back earlier messages. `/chatmode` switches between fade, always and hidden, `/chatstyle` between the styles, `/clear` empties your own chat (`Config.ClearCommand`). Ctrl+Tab switches the tabs when they are on. The mouse wheel or PageUp / PageDown scrolls back through the history; a hint shows when new messages arrive below.

## Config

`config.lua` starts with what most servers change: language, names, theme, style, tabs and `Config.Debug`. Below: position, key, fade, message limit and cooldown, name fallback and format, the optional commands, the demo command, chat_theme loading, txAdmin announcements and single-word text changes.

Languages: `en`, `hu`, `de`, `fr`, `es`, `it`, `pl`, `pt` (set `Config.Locale`). `pt` is Brazilian Portuguese, worded to read naturally in Portugal too where possible.

## Console and debug

At start the server console gets one line:

```
[concept_chat] 1.0.0 | running as: chat | framework: qbx_core | names: character | theme: from concept_ui
```

A warning shows when something will not work the way the config asks, for example character names with no framework running. Errors in another script's message hook or mode print in red with the script's name. `Config.Debug = true` adds a few notes; with it off nothing else is printed. Player messages are printed too, like the default chat does (txAdmin keeps them in its log); `Config.ConsoleLog = false` turns that off.

## Troubleshooting

- The chat does not start and the console says it could not find dependency concept_bridge: the bridge is missing, has another folder name, or failed to start. Name it `concept_bridge`, put `ensure concept_bridge` above `ensure chat`, and check the bridge's own errors (often ox_lib, oxmysql or OneSync missing).
- The console says another resource called chat is running: the default chat is still started. Remove `ensure chat` for it, or delete its folder, and name this one `chat`.
- A script fails with "No such export addMessage in resource chat": this folder is still called `concept_chat`. Rename it to `chat`.
- Names show the FiveM name instead of the character: the character is not loaded yet, or the bridge found no framework. Check the startup line (`framework:`) and start the framework before the bridge.
- `/me` shows twice: another script already has it. Leave `Config.Commands.me.enabled = false`.
- The chat ignores `Config.Theme`: concept_ui is running and the chat follows it. Set `Config.FollowUiTheme = false`.
- The startup line never shows and scripts use the FiveM chat: `set resources_useSystemChat true` is in `server.cfg`. Set it to `false`.
- `/cchatdemo` says no access: add `add_ace group.admin concept_chat.demo allow`, or set `Config.Demo.permission = false`.

## Tests

`lua test/name_spec.lua`, `lua test/chat_spec.lua` and `node --test test/`. `tests/chat_compat` is an in-game test resource, not loaded by default; see `docs/CHAT_COMPAT.md`.

## Release

`tools/package-release.ps1` builds `dist/concept_chat-<version>.zip` with one `chat/` folder: the resource, `locales/`, the licences, README, CHANGELOG and the docs. Tests, CI, tools and files only meant for us stay out, and the script checks the zip before it finishes.

```powershell
powershell -ExecutionPolicy Bypass -File tools/package-release.ps1
```

## License

Free to use. MIT. Fonts are SIL OFL 1.1, see `THIRD_PARTY_LICENSES.md`.
