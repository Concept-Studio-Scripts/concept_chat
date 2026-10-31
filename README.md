# concept_chat

A chat for FiveM that takes the place of the default `chat` resource. Scripts written for the default chat keep working: the same events, exports, templates, suggestions and modes.

This is an independent implementation. It shares no code with the default chat resource; only the public events and exports are the same, so other scripts can talk to it.

Standalone. Works with or without concept_ui and concept_hud, and with any framework.

## Install

1. Remove or stop the default `chat` from `server.cfg`.
2. Put this folder in `resources` and name it `chat`, then `ensure chat`.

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

`chat_theme` metadata from other resources is read too, so existing chat themes load their stylesheet and templates (`Config.ChatThemes`).

## Names

`Config.Names` picks what shows as the author of a player message: `character` (ESX, QBCore, Qbox or ox_core name), `player`, `both`, `id` or `anonymous`. `Config.Fallback` is the order to try when the first is missing, and `Config.NameFormat` wraps it, for example `'[{id}] {name}'`. Names are cached per player and refreshed when a character loads.

## Optional commands

`/me`, `/do`, `/ooc` and `/looc` are in `Config.Commands` and off by default, so a server's own versions keep working.

## Players

T opens the chat (rebind under Settings, Key Bindings, FiveM). Tab completes a command or switches mode, Up and Down bring back earlier messages. `/chatmode` switches between fade, always and hidden.

## Config

Everything is in `config.lua`: position, the position while concept_hud runs, theme (`default`, `midnight`, `light`), main colour, size, key, fade time, message limit, cooldown, names, commands and locale (en, hu, de, fr, es, it, pl, pt).

## Tests

`lua test/name_spec.lua`, `lua test/chat_spec.lua` and `node --test test/`. `tests/chat_compat` is an in-game test resource, not loaded by default; see `docs/CHAT_COMPAT.md`.

## License

MIT. Fonts are SIL OFL 1.1, see `THIRD_PARTY_LICENSES.md`.
