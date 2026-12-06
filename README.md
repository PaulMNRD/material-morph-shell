# Material Morph Shell

A Material 3 dynamic island for Wayland: one surface at the top of each
screen that morphs between states. Built on [Quickshell](https://quickshell.org).

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Nix flake](https://img.shields.io/badge/nix-flake-5277C3.svg?logo=nixos&logoColor=white)](flake.nix)
[![CI](https://github.com/PaulMNRD/material-morph-shell/actions/workflows/ci.yml/badge.svg)](https://github.com/PaulMNRD/material-morph-shell/actions/workflows/ci.yml)

> **Status: early development (M3).** Every island state of the design works:
> Idle, media, notifications, OSD, charging, low battery and the recording
> bubble. The dashboard and the launcher are coming; see the milestones in
> [`AGENTS.md`](AGENTS.md).

<!-- Demo GIF and theme screenshots: added in M6. -->

## Features

- One island per monitor that morphs between states: size, radius and
  content animate with Material 3 motion.
- Idle: workspaces (Hyprland), clock, Wi-Fi and battery.
- Volume OSD (PipeWire) and brightness OSD (`brightnessctl`); scroll on the
  OSD to adjust.
- Media (MPRIS): title, artist and live level bars; hover for art, controls
  and a wavy progress bar; scroll to seek.
- Notification daemon: actions, inline reply, Do not disturb.
- Charging and low-battery states (UPower), with a power-saver shortcut.
- Screen recording bubble beside the island (Hyprland); click to stop.
- Live-reloading JSON configuration and themes; clicks outside the island
  pass through.

## Requirements

- A Wayland compositor with `wlr-layer-shell`.
  - **Tier 1:** Hyprland.
  - **Tier 2:** niri, Sway, river and other layer-shell compositors
    (compositor-specific features disabled).

## Installation

### Nix

Try it without installing:

```sh
nix run github:PaulMNRD/material-morph-shell
```

Home Manager module: coming in M6.

### Other distributions

`scripts/install.sh`: coming in M6.

## Quick start

From a checkout:

```sh
git clone https://github.com/PaulMNRD/material-morph-shell.git
cd material-morph-shell
nix run .
```

Autostart in Hyprland:

```ini
exec-once = material-morph-shell
```

## Configuration

Optional. Create `~/.config/material-morph-shell/config.json`; changes apply as soon as you save:

```json
{
  "$schema": "https://raw.githubusercontent.com/PaulMNRD/material-morph-shell/main/schema/config.schema.json",
  "theme": "catppuccin-mocha",
  "modules": { "idle": { "clockFormat": "HH:mm" } }
}
```

Every key, its type and default: [docs/configuration.md](docs/configuration.md).
Full example: [examples/config.json](examples/config.json).

## Themes

Built in: `catppuccin-mocha` (default) and `material-default`; more in M5.
Your own themes go in `~/.config/material-morph-shell/themes/`. See
[docs/theming.md](docs/theming.md).

## Troubleshooting

**No notifications in the island.** Another notification daemon owns
`org.freedesktop.Notifications`; the log says which:

```
WARN qml: [notifications] dunst (pid 1234) is the notification daemon; stop it to get notifications in the island.
```

Stop and disable it (`systemctl --user disable --now dunst`, or remove
`exec-once = mako` / `swaync` from your Hyprland config). The island picks
notifications up within 10 s, no restart needed.

More in M6.

## Contributing

Development shell, with Quickshell, `qmllint`, `qmlformat` and `nixfmt`:

```sh
nix develop
quickshell -p ./shell      # run from source
scripts/qmllint.sh shell   # lint
nix flake check            # everything CI runs
```

## License

[MIT](LICENSE).

## Acknowledgements

- [Quickshell](https://quickshell.org) by outfoxxed and contributors.
- [Catppuccin](https://catppuccin.com), the palette of the reference theme.
