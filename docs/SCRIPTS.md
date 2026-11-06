# For script developers

[README](../README.md) · [Look and editor](THEMES.md) · [Configuration](CONFIG.md) · [For scripts](SCRIPTS.md) · [Troubleshooting](TROUBLESHOOTING.md)

concept_chat keeps the default chat's events and exports, so scripts written for it need no changes. This page lists them and what the chat adds on top.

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
- `item`: the items of the inventory concept_bridge uses
- `model`, `vehicle` or `car`: the game's vehicle models
- `weather`: the weather types
- choices written in the help, like `on | off` or `poly, box, sphere`

A plain `RegisterCommand` sends nothing about its arguments. Describe those commands in `Config.Suggestions` in `config.lua`. When a script does describe its command, its own text wins and the table only fills the gaps, such as the values of an argument.

`chat_theme` metadata from other resources is read too, so existing chat themes load their stylesheet and templates (`Config.ChatThemes`). Their `default`, `defaultAlt` and `print` templates are left out, so a theme like qbx_chat_theme or esx_chat_theme cannot replace the normal message row and its name tag.

## Concept Bridge

The chat needs [Concept Bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 or newer. Start it before the chat (`ensure concept_bridge` above `ensure chat`).

- Character names come from the bridge's `Framework` module, so every framework the bridge supports works with `Config.Names = 'character'`.
- The `item` suggestions come from the bridge's `Inventory` module, so they list the items of whatever inventory the bridge uses.
- The startup line shows the framework the bridge found.

FiveM cannot check versions in `dependency`, so an older bridge is not caught at start. Use 1.0.0 or newer. With ESX the name comes from the `firstName` and `lastName` the bridge reads; if your ESX keeps names elsewhere, the chat shows the next name in `Config.Fallback`.
