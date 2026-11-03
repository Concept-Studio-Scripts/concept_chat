> Note for Kristof: this is a draft. Rewrite it in your own words before posting, and post it yourself. The Cfx rules allow links to Discord (support only), Tebex, YouTube and the public GitHub repo as the download. Make the repo public and publish the v1.0.0 release with the zip before posting. Cfx allows one release post every 48 hours, so post this one at least two days after Concept UI (or the other way round). Delete this note.

# [FREE] Concept Chat: a drop-in replacement for the default chat

Concept Chat is a free, open-source chat for FiveM by Concept Studio. It takes the place of the default `chat` resource, and scripts written for the default chat keep working with no changes. MIT licensed, no build step.

Questions, ideas or help: our Discord, https://discord.com/invite/HPTZzHHwe6. You do not need it to download or run the script; the download is further down.

## Preview

TODO Kristof: upload the chat GIFs here (messages, suggestions with values, themes, modes).

Full showcase video: TODO Kristof: YouTube link

## What's in it

- The same events and exports as the default chat (`chat:addMessage`, `chatMessage`, `chat:addSuggestion`, templates, modes, message hooks), and `provide 'chat'`, so `dependency 'chat'` keeps working.
- Command suggestions that also list the values an argument takes: online players, inventory items, vehicle models, weather types, or choices from the help text. Filtered as you type, picked with Tab, a click or Up and Down.
- Character names on ox_core, Qbox, QBCore and ESX through Concept Bridge, or the player name, both, the server id or anonymous, with a fallback order and a name format.
- Colour codes, bold, underline and strikethrough, templates, and `chat_theme` stylesheets from other resources.
- Three themes and any main colour. While Concept UI runs, the chat follows its look, including changes made in its `/editui` editor.
- Fade, always and hidden modes per player, a cooldown checked on the server, and text in args always escaped.
- Optional `/me`, `/do`, `/ooc` and `/looc`, off by default.
- Eight languages, right-to-left text, and input methods for Chinese, Japanese and Korean.
- `/cchatdemo` shows everything once; `/cchattest` tests every feature and what other scripts use.

## Requirements

- Concept Bridge 1.0.0 or newer (free, GPL-3.0): https://github.com/Concept-Studio-Scripts/concept_bridge
- What the bridge needs: server artifacts 6116 or newer, OneSync, ox_lib and oxmysql.
- Optional: Concept UI (shared theme), Concept HUD.

## Install

1. Remove or stop the default `chat`.
2. Install Concept Bridge and what it needs.
3. Download the zip below. The folder inside is already called `chat`; put it in `resources`.
4. In `server.cfg`:

```
ensure oxmysql
ensure ox_lib
# your framework and inventory
ensure concept_bridge
ensure chat
add_ace group.admin concept_chat.demo allow
```

5. If `server.cfg` has `set resources_useSystemChat true`, set it to `false`.

The README is in English, Hungarian, German, Spanish, French, Italian, Polish and Portuguese.

## Performance

TODO Kristof: resmon numbers, idle and with the chat open.

| State | resmon |
| --- | --- |
| Idle | TODO |
| Chat open, typing | TODO |

## Download

Download (zip, free): https://github.com/Concept-Studio-Scripts/concept_chat/releases/latest
Source and docs: https://github.com/Concept-Studio-Scripts/concept_chat
Support: https://discord.com/invite/HPTZzHHwe6

| | |
|---|---|
| Code is accessible | Yes |
| Subscription-based | No |
| Lines (approximately) | 3,400 (Lua, JavaScript, CSS and HTML, without tests) |
| Requirements | concept_bridge (which needs ox_lib and oxmysql) |
| Support | Yes (Discord) |

## More from Concept Studio

- Concept UI, notifications, menus and dialogs in the same look, also free: TODO Kristof: link to the Concept UI forum post. Download: https://github.com/Concept-Studio-Scripts/concept_ui/releases/latest
- Concept HUD and more on the store: https://store.conceptstudio.store
