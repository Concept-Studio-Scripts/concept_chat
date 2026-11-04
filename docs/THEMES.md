# Chat themes and colours

concept_chat has its own look. It does not read concept_ui's colours, and `/editui` does not change the chat, so both can look different. To make them match, set the same values in both.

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
