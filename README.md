# Concept Chat

A free chat for FiveM by Concept Studio that takes the place of the default `chat` resource. Scripts written for the default chat keep working: the same events, exports, templates, suggestions and modes. On top of that it has five styles, IC and OOC tabs, command suggestions that list their values, and an in-game editor for the whole look.

![Concept Chat: command values, styles, the /editchat editor and the saved look](docs/images/preview.jpg)

English · [Magyar](docs/README.hu.md) · [Deutsch](docs/README.de.md) · [Español](docs/README.es.md) · [Français](docs/README.fr.md) · [Italiano](docs/README.it.md) · [Polski](docs/README.pl.md) · [Português](docs/README.pt.md)

## What is in it

- A drop-in for the default chat: `chat:addMessage`, `chatMessage`, suggestions, templates, modes and `exports.chat` all work as before
- Five styles (classic, glass, depth, neon, minimal), three input bars and a background opacity slider
- All, IC and OOC tabs with message counts; a message typed in the OOC tab goes out as OOC
- Command suggestions that list their values while you type: players, items, vehicles, weather, or the script's own
- Roleplay names from the framework (ox_core, Qbox, QBCore, ESX through concept_bridge)
- Optional `/me`, `/do`, `/ooc` and `/looc`, each local or global
- `/editchat` to change colours, size, fade, rows and width live, saved for yourself or for the whole server
- `/clear`, a scrollable history, eight languages

It looks best with [concept_ui](https://github.com/Concept-Studio-Scripts/concept_ui), but does not need it.

## Requirements

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 or newer (free), started before the chat.
- Optional: concept_ui, concept_hud.

## Install

1. Back up the default `chat` folder and remove it (or take its `ensure` out of `server.cfg`).
2. Put this folder in `resources` and name it `chat`.
3. In `server.cfg`:

   ```cfg
   ensure concept_bridge
   ensure chat
   add_ace group.admin concept_chat.demo allow
   add_ace group.admin concept_chat.edit allow
   ```

4. If `server.cfg` has `set resources_useSystemChat true`, set it to `false`. With `true` the server loads FiveM's built-in chat and skips the `chat` folder.
5. Join and type `/cchatdemo`.

## Commands

| Command | Who | What it does |
| --- | --- | --- |
| T | everyone | Opens the chat. Tab completes, Up and Down bring back earlier messages, Ctrl+Tab switches tabs |
| `/chatstyle` | everyone | Picks a style: classic, glass, depth, neon, minimal |
| `/chatmode` | everyone | Fade, always or hidden |
| `/clear` | everyone | Empties your own chat |
| `/editchat` | everyone, `concept_chat.edit` | The editor. Save for me, or Save for everyone with the ACE |
| `/cchatdemo` | `concept_chat.demo` | Shows what the chat can do |
| `/cchattest` | `concept_chat.demo` | Tests everything in game and writes a report |
| `editchat reset` | server console | Back to `config.lua` |

## For script developers

Nothing changes for scripts written for the default chat:

```lua
TriggerClientEvent('chat:addMessage', -1, { color = { 255, 80, 80 }, args = { 'SERVER', 'Restart in 5 minutes' } })
```

A suggestion can list the values of an argument; the default chat ignores the extra field, so it is safe to send either way:

```lua
TriggerEvent('chat:addSuggestion', '/garage', 'Open a garage', {
    { name = 'where', help = 'Which garage', options = { 'legion', 'pier', { value = 'airport', label = 'Airport' } } },
})
```

Every event, export and hook: [docs/SCRIPTS.md](docs/SCRIPTS.md).

## Documentation

| Page | What is in it |
| --- | --- |
| [Look and editor](docs/THEMES.md) | Styles, tabs, input bar, `/editchat`, themes and colours |
| [Configuration](docs/CONFIG.md) | Every setting in `config.lua`, names, optional commands, console |
| [For scripts](docs/SCRIPTS.md) | Events, exports, hooks, modes, command suggestions, Concept Bridge |
| [Troubleshooting](docs/TROUBLESHOOTING.md) | Common problems |
| [Development](docs/DEVELOPMENT.md) | Tests and the release zip |

## Support

Made by Concept Studio. More scripts: [store.conceptstudio.store](https://store.conceptstudio.store). Questions and updates: [Discord](https://discord.com/invite/HPTZzHHwe6).

## License

Free and open source, MIT. This is an independent implementation: it shares no code with the default chat resource, only its public events and exports. Fonts are SIL OFL 1.1, see `THIRD_PARTY_LICENSES.md`.
