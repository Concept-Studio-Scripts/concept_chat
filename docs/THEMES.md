# Look and the chat editor

[README](../README.md) · [Look and editor](THEMES.md) · [Configuration](CONFIG.md) · [For scripts](SCRIPTS.md) · [Troubleshooting](TROUBLESHOOTING.md)

How the chat looks: styles, tabs, the input bar, `/editchat`, and the themes and colours.

## Style and tabs

The theme sets the colours, the style sets how the message list looks. `Config.Style` is the server default: `classic` (the rows as before), `glass` (frosted panel, the blur costs a few frames on weak PCs), `depth` (older rows on top shrink and soften), `neon` (one dark panel with a glowing line in the main colour) or `minimal` (no boxes, a dotted top edge). Players change it with `/chatstyle` or `/chatstyle neon` (saved per player), or in `/editchat`. `Config.StyleCommand = false` removes the command. The style does not depend on concept_ui and works with every theme.

`Config.Tabs` puts All, IC and OOC tabs above the messages while the chat is open, each with its message count. A message is OOC when its name or text starts with a word in `Config.Tabs.ooc` (`OOC`, `LOOC`, `((` by default, so `/ooc` and `/looc` from `Config.Commands` land there), or when it was sent in a chat mode listed in `Config.Tabs.modes`. Everything else, server lines too, is IC. Ctrl+Tab, or Tab while the box is empty, goes to the next tab. The open tab also decides where a plain message goes (`Config.Tabs.routeByTab`, on by default): typed in the OOC tab it goes out as OOC, in the IC tab as a normal IC message, in All as before. The empty box shows "OOC:" while it writes OOC. Commands with `/` work the same in every tab. With `Config.Tabs.mouse = true` the cursor shows while the chat is open and the tabs can be clicked. `enabled = false` removes the bar.

## Input bar and background

`Config.Input` picks the input bar: `classic` (the original bar with the slanted tag), `slim` (thin bar with an underline) or `pill` (round bar with a soft glow). It works with every style and with tabs. `Config.Opacity` (0 to 100, default 100) scales how strong the backgrounds of the message list and the input bar are. 100 is the normal look, lower values let the game show through. 0 removes the panel completely (also neon's dark box and the glass blur), only the text, the tags and the accent line stay. Players can change both in `/editchat` (Input bar and Background) and see it live.

## Chat editor

`/editchat` opens a panel on the right, like concept_ui's `/editui`. It sets the style, the message mode, the place, tabs (on or off, which ones, clickable or not), size, fade time, rows and width. Every change shows on the chat at once, with a few sample lines. Esc or Cancel drops the changes, Reset goes back to the server's defaults (for admins, to config.lua). `/editchat` also has the chat's own colours: theme, main colour, name tag, CMD tag and text, with quick colours, a hue slider, a hex field and Reset colours. They are saved like the rest of the panel and have nothing to do with concept_ui's `/editui`.

- Save for me: kept on the player's PC (KVP), only for them. `/chatmode` and `/chatstyle` change the same settings.
- Save for everyone: admins only. Written to `chat_settings.json` in the resource folder and sent to every player at once. Players who saved their own settings keep theirs.

Admins have the `concept_chat.edit` ACE (`add_ace group.admin concept_chat.edit allow`). `editchat reset` in the server console goes back to config.lua. `Config.EditCommand = false` removes the editor, `Config.PlayerSettings = false` lets only the server's settings count.

## Theme and colours

The chat has its own theme and colours, apart from concept_ui: `Config.Theme`, `Config.Accent`, `Config.NameColor`, `Config.CommandColor`, `Config.TextColor` and `Config.Scale`, and in game `/editchat`. The theme names are the same as concept_ui's, so to match the two, set both the same. The full list is in [the presets and values below](#presets).

## Where the look comes from


Later layers win, key by key:

1. `config.lua`: `Config.Theme`, `Config.Accent`, `Config.NameColor`, `Config.CommandColor`, `Config.TextColor`, `Config.Scale`
2. the server's defaults, saved with "Save for everyone" in `/editchat` (`chat_settings.json`)
3. the player's own, saved with "Save for me" in `/editchat`

## Presets

| Name | Look |
| --- | --- |
| `default` | flat dark panels, hard shadows |
| `midnight` | black panels, thin outlines in the main colour, square corners |
| `light` | white panels, soft shadows, round corners |

concept_ui has presets with the same names.

## Colours

| Setting | Config | Default | Used for |
| --- | --- | --- | --- |
| `accent` | `Config.Accent` | `#0055c4` | bars, mode tags, the input frame, the neon line |
| `nameColor` | `Config.NameColor` | `#0055c4` | the name tag on player messages |
| `cmdColor` | `Config.CommandColor` | `#ffbe1e` | the CMD tag while typing a /command |
| `textColor` | `Config.TextColor` | `''` | message text, `''` = the theme's |

Colours are `#rrggbb` (`#rgb` works too). Text on a light colour turns dark by itself. A colour a script sends with a message (`color = { r, g, b }`) still wins over `nameColor`.

## CSS variables

For chat_theme stylesheets: `--cc-accent`, `--cc-name`, `--cc-warning` (r, g, b), `--cc-text`, `--cc-dim`, `--cc-bg`, `--cc-bg-2`, `--cc-scale`, and `data-theme` on `<html>`.
