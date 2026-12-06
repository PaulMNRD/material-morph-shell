# Changelog

All notable changes to this project are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and the project uses [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added
- Nix flake: package with a `material-morph-shell` wrapper (runtime tools on
  `PATH`, Roboto Flex and Roboto Mono via fontconfig), `nix run`, dev shell,
  formatter and checks (build, qmllint, qmlformat, nixfmt).
- Idle state as drawn: workspace dots (Hyprland), clock, Wi-Fi icon (nmcli)
  and battery percentage (UPower); each part hides itself when its service is
  missing and the island shrinks to fit what is left. Clicks outside the
  island pass through.
- `config.json` with schema-driven defaults and validation, per-key fallback
  with warnings, and live reload. `schema/config.schema.json`,
  `examples/config.json`, `docs/configuration.md`.
- Themes: `catppuccin-mocha` (reference, default) and `material-default`
  (fallback); user themes in `~/.config/material-morph-shell/themes/`, theme by
  id or path, missing roles filled from the fallback, live reload.
  `schema/theme.schema.json`, `docs/theming.md`.
- Island state machine (`IslandState`, `IslandProvider`, `IslandForm`) with the
  Idle provider; `docs/architecture.md`.
- Check validating the schemas, built-in themes and example config.
- Morphing island: size and radius animate with the design's Grow / Shrink
  motion, content swaps with fade + scale; motion tokens honour
  `animations.enabled` and `animations.speed`.
- Transient providers with hold timers that restart on repeated events and
  pause while hovered; expanded forms on hover (`island.expandOnHoverDelayMs`).
- Volume OSD (PipeWire, muted state) and Brightness OSD (`brightnessctl`,
  changes detected through `udevadm monitor`); scroll on the OSD to adjust.
- `island.monitors` and `island.transientsOnFocusedOnly` are applied.
- Media state: compact (art, title · artist, live level bars) and hover
  (art, controls, wavy progress, seek by scrolling).
- Notification daemon: newest notification with its actions, inline reply,
  critical notifications held, Do not disturb, conflict detection with other
  daemons.
- Charging and Low battery states, with power-saver button.
- Split bubble for screen recording (Hyprland screencast events), click to
  stop; `modules.recording.enabled` and `modules.recording.stopCommand`.
- Config keys `modules.battery.lowPriority` (35) and
  `modules.battery.chargingPriority` (25).
