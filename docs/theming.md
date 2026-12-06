# Theming

A theme is one JSON file that gives a colour to every **role**. Components
only ever use role names, so a theme recolours the whole shell.

## Choosing a theme

In `config.json`:

```json
{ "theme": "catppuccin-mocha" }
```

`theme` is either:

- an **id**, looked up first in `~/.config/material-morph-shell/themes/<id>.json`
  (your themes; same id as a built-in overrides it), then in the built-in themes;
- or a **path** to a JSON file (anything containing `/` or ending in `.json`;
  `~/` is expanded).

Saving the theme file, or changing `theme`, applies it at once.

## Built-in themes

| Id | Variant |
|---|---|
| `catppuccin-mocha` | dark — the design's reference theme, default |
| `material-default` | dark — Material 3 baseline; the fallback |

More families arrive in milestone M5.

## File format

Validated by [`schema/theme.schema.json`](../schema/theme.schema.json):

```json
{
  "$schema": "https://raw.githubusercontent.com/PaulMNRD/material-morph-shell/main/schema/theme.schema.json",
  "name": "My Theme",
  "id": "my-theme",
  "variant": "dark",
  "author": "you",
  "source": "https://example.com/palette",
  "colors": {
    "primary": "#cba6f7",
    "…": "one entry per role below"
  }
}
```

- Colours are `#RRGGBB` or `#AARRGGBB`.
- `id` should match the file name.
- A missing or invalid role is taken from `material-default`, with a warning
  in the log.

## Roles

The roles are the Material 3 roles the design uses, plus four the design
needs that Material 3 does not have (`supportingText`, `workspaceOccupied`,
`success`, `brightness`).

| Role | Used for | Catppuccin Mocha |
|---|---|---|
| `primary` | The single accent: active workspace, on-tiles, sliders, primary buttons | Mauve `#cba6f7` |
| `onPrimary` | Text and icons on `primary` | Crust `#11111b` |
| `primaryContainer` | Selected launcher row, notification icon background | Mauve 20 % on Base `#403956` |
| `secondary` | Reserved (the artboards use it only for link hover) | Lavender `#b4befe` |
| `tertiary` | Album-art placeholder | Peach `#fab387` |
| `surface` | The island itself | Crust `#11111b` |
| `surfaceContainerLow` | | Mantle `#181825` |
| `surfaceContainer` | Cards inside the island | Base `#1e1e2e` |
| `surfaceContainerHigh` | Off-tiles, round buttons, island ring | Surface 0 `#313244` |
| `surfaceContainerHighest` | Slider tracks, empty workspaces | Surface 1 `#45475a` |
| `outline` | Chip borders | Surface 2 `#585b70` |
| `onSurface` | Main text and icons | Text `#cdd6f4` |
| `onSurfaceVariant` | Secondary text | Subtext 0 `#a6adc8` |
| `supportingText` | Notification body, selected-row subtitle | Subtext 1 `#bac2de` |
| `workspaceOccupied` | Workspaces with windows that are not focused | Overlay 1 `#7f849c` |
| `error` | Low battery, power button, recording dot | Red `#f38ba8` |
| `onError` | Text and icons on `error` | Crust `#11111b` |
| `success` | Charging | Green `#a6e3a1` |
| `brightness` | Brightness OSD accent | Yellow `#f9e2af` |

## Mapping a palette

Map other palettes the way the design maps Catppuccin Mocha:

- **Accent → `primary`.** One accent only; `primaryContainer` is the accent at
  about 20 % over the base background.
- **Background ladder → surface roles**, darkest first: `surface` (the island)
  < `surfaceContainerLow` < `surfaceContainer` < `surfaceContainerHigh` <
  `surfaceContainerHighest` < `outline`. Light variants invert the ladder.
- **Text ladder:** `onSurface` > `supportingText` > `onSurfaceVariant` >
  `workspaceOccupied`, from most to least contrast.
- **Status colours → semantic roles:** red → `error`, green → `success`,
  yellow → `brightness`.

### Material Default

`material-default` uses the Material 3 baseline dark scheme. The island is the
darkest tone (`surfaceContainerLowest` `#0f0d13`) to match the Mocha mapping;
the rest of the ladder follows the baseline. Material 3 has no
`supportingText`, `success` or `brightness`; they are picked to sit at the
same place as in Mocha (between `onSurface` and `onSurfaceVariant`; a soft
green; a soft yellow).
