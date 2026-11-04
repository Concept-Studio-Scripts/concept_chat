# Changelog

## 1.0.0 (2026-11-04)

First release. The chat that used to live in concept_ui, now its own resource. Free and open source (MIT).

- Tabs pick the channel: a plain message in the OOC tab goes out as OOC (the first chat mode in `Config.Tabs.modes`, else the /ooc look), in the IC tab as IC (`Config.Tabs.routeByTab`).
- Docs in Hungarian, German, Spanish, French, Italian, Polish and Portuguese (`docs/README.*.md`).

- Needs concept_bridge: character names and the framework come from its Framework module, item suggestions from its Inventory module. `/cchattest` checks that it runs.

- Fix: a `chat_theme` resource (qbx_chat_theme, esx_chat_theme, chat-theme-gtao) no longer replaces the built-in `default` message template, which hid the name tag in front of every message.

- Input bar designs: `classic` (the original), `slim`, `pill` (`Config.Input`), selectable in `/editchat`.
- Background opacity 0-100% (0 = no panel at all, only the text and the accent line) for the message list and input bar (`Config.Opacity`), a slider in `/editchat`.

- `/editchat`: a settings panel like concept_ui's `/editui`, with the chat as the live preview. Style, message mode, place, tabs, size, fade, rows and width. Save for me (KVP) or, for admins (`concept_chat.edit`), save for everyone to `chat_settings.json`. `Config.EditCommand`, `Config.EditPermission`, `Config.PlayerSettings`.
- Styles for the message list: `classic`, `glass`, `depth`, `neon`, `minimal` (`Config.Style`). Players pick one with `/chatstyle`, saved per player (`Config.StyleCommand`). Exports `SetChatStyle` and `GetChatStyle`.
- All / IC / OOC tabs above the messages while the chat is open, with counts (`Config.Tabs`). Ctrl+Tab or Tab on an empty box switches, a click too with `mouse = true`.

- `/cchattest` (and `/cstest` together with concept_ui): tests every chat feature and what other scripts use (exports, hooks that change or cancel a message, suggestions, `chat:clear`, the `chatMessage` event, the name cache), asks a few yes / no questions and writes `selftest_results.md` and `.json`. Nothing reaches other players. Settings in `Config.Selftest`.
- Own colours, apart from concept_ui: theme, main colour, name tag, CMD tag and text colour (`Config.Theme`, `Config.Accent`, `Config.NameColor`, `Config.CommandColor`, `Config.TextColor`), also in `/editchat` with quick colours, a hue slider, a hex field and Reset colours. Saved like the other chat settings (config.lua, chat_settings.json, the player's own).
- `/cchatdemo` (colours, templates, modes, suggestions, names), ACE in `Config.Demo`. concept_ui's `/cuidemo` plays it too.
- A startup line in the server console, a small logger, warnings for setups that cannot work, and `Config.Debug`.
- Quick start and Troubleshooting in the README.
- Names (64) and messages (256) are cut on characters, not bytes, so accents and emoji never end in `�`. The input box counts the same way as the server.
- Enter waits while a Chinese, Japanese or Korean input method is composing. Arabic and Hebrew lines pick their own direction. Long names and mode tags no longer push the row wide.
- `noAccess` and the key binding name are in every language; the Lua test checks that all locale files have the same keys.
- Command suggestions list the values an argument takes (`options` in `chat:addSuggestion`, or a name like `on|off`), filtered as you type; Tab, a click or Up / Down picks one. `Config.Suggestions` describes commands that do not describe themselves and fills the gaps of those that do. Without either the chat works the values out: online players for player arguments, inventory items, vehicle models, weather types, and choices written in an argument's help (`Config.SuggestValues`).
- Name tags have a fixed width cap and end in "…" when too long; the last slanted letter is no longer cut; Cyrillic, Greek and other scripts slant like the Latin ones; a right-to-left name stays in front of its message. Stacks of accent marks ("zalgo") are cut to three.
- The input box and suggestions follow the panel's real brightness (a light colour from concept_ui's editor gets dark text), and text on a light name, mode or main colour (yellow) turns dark.
- Lighter under load: messages that arrive together go in once per frame (one layout and scroll, only the rows on screen slide in), and typing a command reuses the command list and argument values instead of rebuilding them on every key. 1000 messages at once went from about 2.5 s of page work to 8 ms; typing a vehicle argument from 0.34 to 0.18 ms per key.
- After Alt-Tab the open chat takes its caret back, so typing goes on.
- `/ooc` (and the other optional commands) take `scope = 'global'` or `'local'` in `Config.Commands`, so OOC can be local or server wide.
- `/clear` empties the player's own chat (`Config.ClearCommand`, false removes it).
- `Config.ConsoleLog = false` keeps player messages out of the server console (on by default, like the default chat).
- The chat keeps focus when it opens, with a blinking caret in the empty box, and no hide stays stuck after a script that hid it stops or the pause menu closes.
- Scroll the history with the mouse wheel or PageUp / PageDown; a hint shows when new messages arrive below.
- The chat scales with the screen resolution (1920 x 1080 base) times `Config.Scale`, and comes back after a resolution change.
- `serverPrint` is a net event like in the default chat and prints to the console.
- A `chat_theme` stylesheet that forces its own font (qbx_chat_theme) no longer changes the chat's fonts.
- A `chat_theme` resource (qbx_chat_theme, esx_chat_theme, chat-theme-gtao) no longer replaces the built-in `default` message template, which hid the name tag in front of every message.
- Input bar designs: `classic` (the original), `slim`, `pill` (`Config.Input`), selectable in `/editchat`.
- Background opacity 0-100% (0 = no panel at all, only the text and the accent line) for the message list and input bar (`Config.Opacity`), a slider in `/editchat`.
- `/editchat`: a settings panel like concept_ui's `/editui`, with the chat as the live preview. Style, message mode, place, tabs, size, fade, rows and width. Save for me (KVP) or, for admins (`concept_chat.edit`), save for everyone to `chat_settings.json`. `Config.EditCommand`, `Config.EditPermission`, `Config.PlayerSettings`.
- Styles for the message list: `classic`, `glass`, `depth`, `neon`, `minimal` (`Config.Style`). Players pick one with `/chatstyle`, saved per player (`Config.StyleCommand`). Exports `SetChatStyle` and `GetChatStyle`.
- All / IC / OOC tabs above the messages while the chat is open, with counts (`Config.Tabs`). Ctrl+Tab or Tab on an empty box switches, a click too with `mouse = true`.
- Same events and exports as the default chat, `provide 'chat'`, message hooks and modes.
- Character, player, both, id or anonymous names with a fallback order, a name format and a per-player cache.
- Default, midnight and light themes, its own position while concept_hud runs.
- `chat_theme` stylesheets and templates from other resources.
- Optional /me, /do, /ooc and /looc, off by default.
