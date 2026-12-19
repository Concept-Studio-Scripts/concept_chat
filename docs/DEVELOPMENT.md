# Development

[README](../README.md) · [Look and editor](THEMES.md) · [Configuration](CONFIG.md) · [For scripts](SCRIPTS.md) · [Troubleshooting](TROUBLESHOOTING.md)

For people who change concept_chat itself.

## Tests

`lua test/settings_spec.lua`, `lua test/name_spec.lua`, `lua test/chat_spec.lua`, `lua test/commands_spec.lua` and `node --test "test/*.test.mjs"`. `tests/chat_compat` is an in-game test resource, not loaded by default; see [CHAT_COMPAT.md](CHAT_COMPAT.md).

## Release

`tools/package-release.ps1` builds `dist/concept_chat-<version>.zip` with one `chat/` folder: the resource, `locales/`, the licences, README, CHANGELOG and the docs. Tests, CI, tools and files only meant for us stay out, and the script checks the zip before it finishes.

```powershell
powershell -ExecutionPolicy Bypass -File tools/package-release.ps1
```
