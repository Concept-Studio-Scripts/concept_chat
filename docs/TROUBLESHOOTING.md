# Troubleshooting

[README](../README.md) · [Look and editor](THEMES.md) · [Configuration](CONFIG.md) · [For scripts](SCRIPTS.md) · [Troubleshooting](TROUBLESHOOTING.md)

Common problems and what to do about them.

- After updating, the console shows `attempt to call a nil value` in `client/main.lua`: the server still uses the old file list. Run `refresh` and then `ensure chat` in the server console, or restart the server.
- The chat stops at start and asks for concept_bridge: `ensure concept_bridge` before `ensure chat`.
- Messages have no name tag on Qbox or ESX: update to this version. qbx_chat_theme and esx_chat_theme may keep their stylesheet (it can change the font), but not the message row.
- The console says another resource called chat is running: the default chat is still started. Remove `ensure chat` for it, or delete its folder, and name this one `chat`.
- A script fails with "No such export addMessage in resource chat": this folder is still called `concept_chat`. Rename it to `chat`.
- Names show the FiveM name instead of the character: the character is not loaded yet, or the bridge found no framework. Check the startup line (`framework:`) and start the framework before the bridge.
- `/me` shows twice: another script already has it. Leave `Config.Commands.me.enabled = false`.
- The chat colours do not change with `/editui`: on purpose, the chat has its own. Set them in `/editchat`, or with `Config.Accent` and the lines next to it.
- The startup line never shows and scripts use the FiveM chat: `set resources_useSystemChat true` is in `server.cfg`. Set it to `false`.
- `/cchatdemo` says no access: add `add_ace group.admin concept_chat.demo allow`, or set `Config.Demo.permission = false`.
