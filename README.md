# concept_chat

A chat for FiveM that takes the place of the default `chat` resource. Scripts written for the default chat keep working: the same events, exports, templates, suggestions and modes.

This is an independent implementation. It shares no code with the default chat resource; only the public events and exports are the same, so other scripts can talk to it.

Standalone. Works with or without concept_ui and concept_hud, and with any framework.

## Quick start

1. Take `ensure chat` out of `server.cfg` (or stop the default chat).
2. Put this folder in `resources` and rename it to `chat`.
3. Add:

   ```cfg
   ensure chat
   add_ace group.admin concept_chat.demo allow
   ```

4. Join and type `/cchatdemo`.
   To test everything, type `/cchattest` (or `/cstest` with concept_ui) and send back `selftest_results.md` from this folder.
5. With concept_ui on the server the chat takes its theme by itself. Start concept_ui before or after, it does not matter.

## Install

1. Remove or stop the default `chat` from `server.cfg`.
2. Put this folder in `resources` and name it `chat`, then `ensure chat`.
3. If `server.cfg` has `set resources_useSystemChat true`, set it to `false`. With `true` the server loads the chat built into FiveM and skips the `chat` folder.

You can also keep the folder name `concept_chat`. `provide 'chat'` then covers resources with `dependency 'chat'`, but `exports.chat:*` calls only work when the folder is called `chat`. If the default chat still runs next to it, concept_chat stays off and says so in the console.

## What other scripts can use

Client events: `chat:addMessage`, `chatMessage`, `chat:addSuggestion`, `chat:addSuggestions`, `chat:removeSuggestion`, `chat:addTemplate`, `chat:clear`, `chat:addMode`, `chat:removeMode`.

Server events: `chatMessage` (call `CancelEvent()` to stop a message), `_chat:messageEntered`, `chat:init`.

Client exports: `addMessage`, `addSuggestion`, `removeSuggestion`, `addTemplate`, `ClearChat`, `IsChatOpen`, `CloseChat`, `SetChatMode`, `GetChatMode`, `SetHidden`.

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
- `item`: the server's items, from concept_bridge when it runs, otherwise from ox_inventory or QBCore
- `model`, `vehicle` or `car`: the game's vehicle models
- `weather`: the weather types
- choices written in the help, like `on | off` or `poly, box, sphere`

A plain `RegisterCommand` sends nothing about its arguments. Describe those commands in `Config.Suggestions` in `config.lua`. When a script does describe its command, its own text wins and the table only fills the gaps, such as the values of an argument.

`chat_theme` metadata from other resources is read too, so existing chat themes load their stylesheet and templates (`Config.ChatThemes`).

## Names

`Config.Names` picks what shows as the author of a player message: `character` (ESX, QBCore, Qbox or ox_core name), `player`, `both`, `id` or `anonymous`. `Config.Fallback` is the order to try when the first is missing, and `Config.NameFormat` wraps it, for example `'[{id}] {name}'`. Names are cached per player and refreshed when a character loads.

## Concept Bridge

The chat does not need [Concept Bridge](https://github.com/Concept-Studio-Scripts/concept_bridge), but it uses it when it runs. Start it before the chat (`ensure concept_bridge` above `ensure chat`).

- Character names come from the bridge's `Framework` module, so every framework the bridge supports works with `Config.Names = 'character'`.
- The `item` suggestions come from the bridge's `Inventory` module, so they list the items of whatever inventory the bridge uses.

Without the bridge the chat reads names straight from ESX, QBCore, Qbox or ox_core, and items from ox_inventory or QBCore. Nothing else changes.

## Optional commands

`/me`, `/do`, `/ooc` and `/looc` are in `Config.Commands` and off by default, so a server's own versions keep working.

## Theme

The chat uses the same theme names and values as concept_ui. While concept_ui runs, the chat follows its look, also changes made with `/editui`. Without it, or with `Config.FollowUiTheme = false`, `Config.Theme`, `Config.Accent` and `Config.Scale` apply. The full list is in [docs/THEMES.md](docs/THEMES.md).

## Players

T opens the chat (rebind under Settings, Key Bindings, FiveM). Tab completes a command or switches mode, Up and Down bring back earlier messages. `/chatmode` switches between fade, always and hidden.

## Config

`config.lua` starts with what most servers change: language, names, theme and `Config.Debug`. Below: position, key, fade, message limit and cooldown, name fallback and format, the optional commands, the demo command, chat_theme loading, txAdmin announcements and single-word text changes.

Languages: `en`, `hu`, `de`, `fr`, `es`, `it`, `pl`, `pt` (set `Config.Locale`). `pt` is Brazilian Portuguese, worded to read naturally in Portugal too where possible.

## Console and debug

At start the server console gets one line:

```
[concept_chat] 1.0.0 | running as: chat | framework: qbx_core | names: character | theme: from concept_ui
```

A warning shows when something will not work the way the config asks, for example character names with no framework running. Errors in another script's message hook or mode print in red with the script's name. `Config.Debug = true` adds a few notes; with it off nothing else is printed.

## Troubleshooting

- The console says another resource called chat is running: the default chat is still started. Remove `ensure chat` for it, or delete its folder, and name this one `chat`.
- A script fails with "No such export addMessage in resource chat": this folder is still called `concept_chat`. Rename it to `chat`.
- Names show the FiveM name instead of the character: the character is not loaded yet, or no supported framework runs. Check the startup line.
- `/me` shows twice: another script already has it. Leave `Config.Commands.me.enabled = false`.
- The chat ignores `Config.Theme`: concept_ui is running and the chat follows it. Set `Config.FollowUiTheme = false`.
- The startup line never shows and scripts use the FiveM chat: `set resources_useSystemChat true` is in `server.cfg`. Set it to `false`.
- `/cchatdemo` says no access: add `add_ace group.admin concept_chat.demo allow`, or set `Config.Demo.permission = false`.

## Tests

`lua test/name_spec.lua`, `lua test/chat_spec.lua` and `node --test test/`. `tests/chat_compat` is an in-game test resource, not loaded by default; see `docs/CHAT_COMPAT.md`.

## License

Free to use. MIT. Fonts are SIL OFL 1.1, see `THIRD_PARTY_LICENSES.md`.
