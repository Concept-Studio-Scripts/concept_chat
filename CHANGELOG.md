# Changelog

## 1.0.0

First release. The chat that used to live in concept_ui, now its own resource.

- One theme with concept_ui: while it runs the chat follows its look (`Config.FollowUiTheme`), docs/THEMES.md lists the values.
- `/cchatdemo` (colours, templates, modes, suggestions, names), ACE in `Config.Demo`. concept_ui's `/cuidemo` plays it too.
- A startup line in the server console, a small logger, warnings for setups that cannot work, and `Config.Debug`.
- Quick start and Troubleshooting in the README.
- Same events and exports as the default chat, `provide 'chat'`, message hooks and modes.
- Character, player, both, id or anonymous names with a fallback order, a name format and a per-player cache.
- Default, midnight and light themes, its own position while concept_hud runs.
- `chat_theme` stylesheets and templates from other resources.
- Optional /me, /do, /ooc and /looc, off by default.
