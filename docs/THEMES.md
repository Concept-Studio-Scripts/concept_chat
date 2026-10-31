# Themes shared by concept_ui and concept_chat

Both resources use the same theme names and the same values, so one setting changes both. This file is the same in both repos.

## How the chat picks its look

1. concept_ui runs and `Config.FollowUiTheme = true` in concept_chat (the default): the chat uses concept_ui's look, including what admins save with `/editui` and a player's own look. It follows changes live.
2. concept_ui is not running, or `Config.FollowUiTheme = false`: the chat uses its own `Config.Theme`, `Config.Accent` and `Config.Scale`.

If concept_ui stops, the chat goes back to its own config. If it starts again, the chat follows it again.

## Presets

| Name | Look |
| --- | --- |
| `default` | flat dark panels, hard shadows, Concept blue |
| `midnight` | black panels, thin outlines in the main colour, square corners |
| `light` | white panels, soft shadows, round corners |

## Values

| Key | Type | Range | Notes |
| --- | --- | --- | --- |
| `preset` | string | one of the presets above | unknown names fall back to `default` |
| `accent` | hex string | `#rrggbb` or `#rgb` | the main colour |
| `background` | hex string | `#rrggbb` | panel colour, optional |
| `opacity` | number | 0.3 to 1 | panel opacity, optional |
| `radius` | number | 0 to 20 px | corners, optional |
| `scale` | number | 0.6 to 2 | size, optional |

There is no blur in any preset, on purpose (it costs frames in game).

## What concept_ui sends

concept_ui fires a client event whenever the look changes (start, `/editui`, `SetTheme`), and the same table comes from an export:

```lua
AddEventHandler('concept_ui:themeChanged', function(t) end)
local t = exports.concept_ui:GetSharedTheme()
-- t = { preset, accent, background, background2, radius, light, scale }
```

`background` and `background2` are ready CSS colours (`rgba(...)`) with the opacity already applied, `radius` is in px before scaling, `light` is true for light panels.

## CSS variables

| Meaning | concept_ui | concept_chat |
| --- | --- | --- |
| main colour (r, g, b) | `--cn-accent` | `--cc-accent` |
| panel | `--cn-bg` | `--cc-bg` |
| raised panel | `--cn-bg-2` | `--cc-bg-2` |
| text | `--cn-text` | `--cc-text` |
| dim text | `--cn-dim` | `--cc-dim` |
| size | `--cn-scale` | `--cc-scale` |
| preset | `data-theme` on `<html>` | `data-theme` on `<html>` |