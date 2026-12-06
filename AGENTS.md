# AGENTS.md — Instructions for the coding agent

> Project name: **Material Morph Shell**. Technical identifier (package, binary, config directory, IPC): `material-morph-shell`.
> This file is the single source of truth for **how** this project is built. The design (§2) is the single source of truth for **what it looks like and how it behaves visually**. Read both fully before writing any code, and re-read the relevant sections before starting each milestone.

---

## 1. Mission

Build **Material Morph Shell** (`material-morph-shell`): an open-source **dynamic island** shell for Wayland, written as a **Quickshell** (QML) configuration.

A *dynamic island* is **one single surface** anchored to the screen edge that **morphs** (size, shape, content) depending on the shell state. There is never more than one island per monitor; states replace each other through animated transitions, never by spawning extra windows (the only exception is the split bubble defined in the design).

The project must be:

1. **Faithful to the existing design** (§2).
2. **Material Design 3 compliant** (color roles, shape, typography, motion).
3. **Themeable**: ships many popular themes and lets users add their own.
4. **Configurable** through a single, simple, documented JSON file — no QML knowledge required.
5. **Packaged as a Nix flake** that bundles every runtime dependency, plus a Home Manager module and a non-Nix install script.
6. **Documented like a serious open-source project.**

---

## 2. Design reference — the source of truth

The visual design is **already done**. Development **must be based on it**. Your job is to implement it faithfully in Quickshell, not to redesign it.

### 2.1 Where it is
- Original canvas: https://claude.ai/artifact/PYv5shvvq2sXEpjAsB7q2x
- If design is missing or incomplete, stop and ask the maintainer to update it; do not guess.

---

## 3. Ground rules for the agent

1. **Never invent Quickshell APIs.** Before using any type/property, check the official docs (https://quickshell.org/docs/ or the source on git.outfoxxed.me/quickshell/quickshell). If something is unclear, write a minimal test in `sandbox/` and run it.
2. **No hardcoded visual values in components.** Everything goes through the `Theme`, `Tokens` and `Config` singletons (§6–§8), whose values come from the design.
3. **Every feature must degrade gracefully**: missing service (no battery, no MPRIS player, no brightness device, no Bluetooth adapter) → the related module silently disables itself, logs one warning, and the island keeps working.
4. **Work milestone by milestone** (§12). Each milestone ends with: code runs via `nix run .`, `nix flake check` passes, docs updated, one or more small commits.
5. **Commits** follow Conventional Commits (`feat:`, `fix:`, `docs:`, `refactor:`, `chore:`, `theme:`).
6. **When a decision is covered neither by the design nor by this file**, pick the simplest option consistent with both, write it down in `docs/decisions.md` (one short entry: context / decision / why), and continue.
7. **Stop and ask the maintainer** only for: any change to the design, license changes, adding a new hard runtime dependency, breaking the config schema, or dropping a supported compositor.

---

## 4. Tech stack & constraints

| Area | Choice |
|---|---|
| Shell toolkit | Quickshell (QML / Qt 6), pinned via flake input |
| Display protocol | Wayland, `wlr-layer-shell` (`PanelWindow` / `WlrLayershell`) |
| Compositors | **Tier 1**: Hyprland. **Tier 2**: any wlr-layer-shell compositor (niri, Sway, river…) with compositor-specific features disabled |
| Audio | `Quickshell.Services.Pipewire` |
| Media | `Quickshell.Services.Mpris` |
| Notifications | `Quickshell.Services.Notifications` (`NotificationServer`) — the island **is** the notification daemon (document the conflict with mako/dunst/swaync) |
| Battery | `Quickshell.Services.UPower` |
| Bluetooth | `Quickshell.Bluetooth` |
| Workspaces | `Quickshell.Hyprland` (Tier 1), compositor abstraction in `services/Compositor.qml` |
| Brightness | `brightnessctl` via `Quickshell.Io.Process` |
| Wi-Fi | `nmcli` via `Quickshell.Io.Process` |
| Clipboard (launcher mode) | `cliphist` + `wl-clipboard` |
| Night light | `hyprsunset` (Hyprland) or `wlsunset` (others) |
| Config / themes I/O | `Quickshell.Io.FileView` + `JsonAdapter`, with live reload |
| Fonts & icons | Those specified by the design, shipped by the flake |
| Packaging | Nix flake (+ Home Manager module), `install.sh` for non-Nix users |
| License | MIT |

---

## 5. Repository layout

```
.
├── flake.nix / flake.lock
├── design/                    # exported artboards (PNG + HTML) — read-only reference
├── nix/
│   ├── package.nix            # derivation + wrapper
│   ├── hm-module.nix          # Home Manager module
│   └── checks.nix             # lint + schema validation
├── shell/                     # Quickshell config root (what `quickshell -p` points to)
│   ├── shell.qml              # entry point: one Island per screen (Variants over Quickshell.screens)
│   ├── core/                  # singletons (pragma Singleton)
│   │   ├── Config.qml         # loads + validates + merges user config with defaults
│   │   ├── Theme.qml          # loads active theme, exposes colour roles
│   │   ├── Tokens.qml         # shape / motion / typography / spacing tokens from the design
│   │   └── IslandState.qml    # state machine & priority arbitration (§7)
│   ├── island/
│   │   ├── Island.qml         # the morphing surface (PanelWindow + animated container)
│   │   └── IslandContainer.qml
│   ├── modules/               # one folder per island state provider
│   │   ├── idle/ media/ notifications/ osd/ battery/ recording/ dashboard/ launcher/
│   │   └── each: Provider.qml (logic) + Compact.qml + Expanded.qml (views)
│   ├── components/            # reusable widgets as drawn in the design (sliders, tiles, chips, buttons…)
│   └── services/              # wrappers around system services (Audio, Brightness, Network, Compositor…)
├── themes/                    # built-in themes, one JSON per variant
├── schema/
│   ├── config.schema.json
│   └── theme.schema.json
├── examples/config.json
├── scripts/
│   ├── install.sh             # non-Nix install
│   └── check-themes.py        # schema + WCAG contrast validation
├── docs/
│   ├── configuration.md  theming.md  architecture.md  decisions.md
│   └── assets/                # screenshots / GIFs
├── README.md  CONTRIBUTING.md  CHANGELOG.md  LICENSE  CODE_OF_CONDUCT.md
└── .github/                   # issue/PR templates, CI workflow (nix flake check)
```

---

## 6. Material Design 3 implementation

The design already applies Material Design 3. Your job is to **encode it**, not to reinterpret it.

- `core/Theme.qml` exposes **colour roles by name**. Components use role names only, never hex values.
- `core/Tokens.qml` exposes the **shape, type, spacing and motion tokens** shown in the design, under semantic names (e.g. `radius.islandExpanded`, `motion.grow`, `type.label`), so a component never knows the raw value.
- State layers (hover / pressed / focus) follow MD3 conventions unless the design shows otherwise.
- Motion: implement the design's curves with `Easing.BezierSpline` and `Behavior`s on the container's size and radius; content transitions follow the design's content-swap rule. Content never pops.
- All durations are multiplied by `config.animations.speed`; `config.animations.enabled = false` → durations 0.
- Performance target: no dropped frames on a 60 Hz screen during a morph. Animate the container and use `clip: true`; avoid animating properties that force relayout of complex children.
- Accessibility: keep the contrast of the reference theme in every theme (§9.4); interactive elements are reachable by keyboard when the view takes focus (launcher, dashboard, notification reply).

---

## 7. Island architecture (state machine)

The **which/when** of each state (content, trigger, duration, priority order, forms) is defined by the Island states artboard. This section defines **how** to implement it.

### 7.1 Concepts
- **Provider**: a module that may request the island. Each provider exposes: `id`, `active` (bool), `priority` (int), `kind` (`persistent` | `transient` | `user`), `timeout` (ms, transient only), `compactComponent`, `expandedComponent`.
- **IslandState** singleton picks, at any time, the **active provider with the highest priority**. Ties → most recently activated wins.
- **Transient** providers (e.g. OSD, notification, charging) show for their `timeout`, then release the island; the island returns to the best persistent provider. Repeated events reset the timer (e.g. scrolling volume keeps the OSD open).
- **Persistent** providers (e.g. media playing, low battery) stay as long as `active` is true.
- **User** views (dashboard, launcher) are opened explicitly and keep the island until closed.
- `idle` is the fallback provider with the lowest priority and is always active.
- Priorities and timeouts default to the design's values and are overridable in config.

### 7.2 Forms
- Each provider may have a compact form and an expanded form, as drawn in the design. The triggers to expand/collapse (hover, click, scroll) are those described in the design.
- The **split** form (a second bubble beside the island for live activities such as screen recording) is a separate small surface managed by `IslandState`; at most one split bubble at a time.
- The container size is derived from the current form's `implicitWidth` / `implicitHeight`; never hardcode a state's size in the container.

### 7.3 Input
- The island window uses a layer-shell surface with an **input mask matching the visible island only** — clicks outside must pass through to windows below.
- Keyboard focus is taken only when needed (launcher, dashboard, notification reply) and released on close / `Escape`.

### 7.4 Multi-monitor
`config.island.monitors`: `"all"`, `"focused"`, or a list of output names. Transient events (notifications, OSD) appear on the focused monitor only when `"all"` is set, to avoid duplicates (configurable).

### 7.5 IPC
Expose IPC commands via Quickshell `IpcHandler` so users can bind keys in their compositor, at least: `toggle launcher`, `toggle dashboard`, `dnd on|off|toggle`, `theme <id>`. Document them in the README.

---

## 8. Configuration (JSON)

### 8.1 Location & loading
- Path: `$XDG_CONFIG_HOME/material-morph-shell/config.json` (fallback `~/.config/material-morph-shell/config.json`).
- Missing file → run with defaults and log where to create it. Never crash.
- Loaded with `FileView { watchChanges: true }` → **live reload** on save.
- User values are **deep-merged** over defaults. Unknown keys → warning. Invalid types/values → warning + default for that key only.
- `schema/config.schema.json` (JSON Schema draft 2020-12) is the contract; `examples/config.json` includes `"$schema"` so editors give autocompletion.
- **Defaults equal the design.** A user with an empty config gets exactly the design.

### 8.2 What is configurable
Keep the file small. Users configure **behaviour and preferences**, not the design itself:
- `theme`: theme id or path.
- `island`: monitors, expand-on-hover delay, shadow on/off.
- `font`: family override and global scale (defaults from the design).
- `animations`: enabled, speed multiplier.
- `modules.<name>`: `enabled`, `priority`, `timeoutMs`, and a few module-specific options (clock format, preferred MPRIS players, low-battery threshold, do-not-disturb, launcher modes, dashboard tiles).

### 8.3 Example shape

```json
{
  "$schema": "https://raw.githubusercontent.com/PaulMNRD/material-morph-shell/main/schema/config.schema.json",
  "theme": "catppuccin-mocha",
  "island": { "monitors": "all", "shadow": true },
  "animations": { "enabled": true, "speed": 1.0 },
  "modules": {
    "idle":          { "clockFormat": "HH:mm" },
    "media":         { "enabled": true, "preferredPlayers": ["spotify", "mpv"] },
    "notifications": { "enabled": true, "doNotDisturb": false },
    "osd":           { "enabled": true },
    "battery":       { "enabled": true },
    "launcher":      { "modes": ["apps", "windows", "clipboard", "emoji", "run"] },
    "dashboard":     { "tiles": ["wifi", "bluetooth", "dnd", "nightlight"] }
  }
}
```

Rules: every key optional, every default documented in `docs/configuration.md` (table: key / type / default / description). Any schema change → update schema, example, docs, HM module and CHANGELOG in the same commit.

---

## 9. Theming

### 9.1 Theme file format (`theme.schema.json`)
```json
{
  "$schema": "../schema/theme.schema.json",
  "name": "Catppuccin Mocha",
  "id": "catppuccin-mocha",
  "variant": "dark",
  "author": "…",
  "source": "https://catppuccin.com",
  "colors": {
    "primary": "#…",
    "...": "every colour role defined in the Theme tokens artboard"
  }
}
```
- The list of required roles is exactly the list in the Theme tokens artboard.
- Optional `"extends": "<theme-id>"` → only override some roles.
- Colours as `#RRGGBB` or `#AARRGGBB`.

### 9.2 Built-in themes (one file per variant, mapped faithfully from the official palettes)
- Catppuccin: latte, frappe, macchiato, **mocha (the design's reference theme — must match the artboards exactly)**
- Gruvbox: dark, light
- Rosé Pine: main, moon, dawn
- Nord
- Tokyo Night: night, storm, day
- Dracula, Everforest (dark/light), Kanagawa, One Dark
- `material-default` (baseline MD3 dark/light) — the fallback theme

Mapping guideline: map every other palette **the same way the design maps Catppuccin Mocha** (same kind of colour for each role: accent → primary, background ladder → surface roles, status colours → semantic roles). Light variants invert the background ladder. Document the mapping per family in `docs/theming.md`.

### 9.3 User themes
- Directory: `$XDG_CONFIG_HOME/material-morph-shell/themes/*.json`. User themes with the same `id` override built-ins.
- `"theme"` in config accepts an id **or** a path to a JSON file.
- Live reload when the theme file changes. Theme switch animates colours.
- Invalid/missing roles → filled from `material-default` with a warning.

### 9.4 Quality gate
`scripts/check-themes.py` (run in `nix flake check`): validates every theme against the schema and checks WCAG contrast ≥ 4.5:1 for each text / background pair used in the design. Failing themes fail CI.

---

## 10. Nix flake & installation

### 10.1 Flake outputs (systems: `x86_64-linux`, `aarch64-linux`)
- `inputs`: `nixpkgs` (unstable), `quickshell` (`git+https://git.outfoxxed.me/quickshell/quickshell`, `inputs.nixpkgs.follows = "nixpkgs"`).
- `packages.<system>.default` / `material-morph-shell`: copies `shell/`, `themes/`, `schema/` into `$out/share/material-morph-shell` and installs a wrapper `$out/bin/material-morph-shell` (via `makeWrapper`) that runs `quickshell -p $out/share/material-morph-shell` with all runtime deps on `PATH` (`brightnessctl`, `networkmanager`, `cliphist`, `wl-clipboard`, night-light tool…) and the design's fonts available (via `fontconfig` / `FONTCONFIG_FILE`).
- `apps.<system>.default` → `nix run github:PaulMNRD/material-morph-shell` works out of the box.
- `homeManagerModules.default`:
  - `programs.material-morph-shell.enable`
  - `programs.material-morph-shell.package`
  - `programs.material-morph-shell.settings` (attrset → written to `config.json` with `builtins.toJSON`; typed with `lib.types` mirroring the schema where practical, `freeformType` otherwise)
  - `programs.material-morph-shell.themes.<name>` (attrset or path → files in `themes/`)
  - `programs.material-morph-shell.systemd.enable` → user service bound to `graphical-session.target`, `Restart=on-failure`
- `nixosModules.default` (thin: installs package + fonts).
- `devShells.default`: quickshell, qt6 tools (`qmllint`, `qmlformat`), python3 + jsonschema, nixfmt.
- `formatter`: `nixfmt-rfc-style`.
- `checks`: build, `qmllint` on all QML, `qmlformat` check (or equivalent), theme/config schema validation, HM module eval test.

### 10.2 Non-Nix install (`scripts/install.sh`)
- POSIX `sh`, `set -eu`, idempotent, `--prefix` and `--uninstall` flags, `--dry-run`.
- Checks for quickshell, runtime tools and fonts; prints distro-agnostic hints if missing (never auto-installs system packages without an explicit flag).
- Installs files to `~/.local/share/material-morph-shell`, a launcher to `~/.local/bin/material-morph-shell`, copies `examples/config.json` only if no config exists, optional systemd user unit.

---

## 11. Documentation

### 11.1 README.md (in this order)
1. Logo/title ("Material Morph Shell") + one-line description + badges (license, Nix flake, CI)
2. Demo GIF (morph between states) + screenshots of 3–4 themes
3. Features (bullet list)
4. Requirements (Wayland + layer-shell compositor; tier list)
5. Installation: Nix (`nix run`, flake input + Home Manager example), other distros (`install.sh`)
6. Quick start (start it, autostart in Hyprland: `exec-once = material-morph-shell`, keybinds for IPC commands)
7. Configuration (short example + link to `docs/configuration.md`)
8. Themes (list of built-ins with small preview + link to `docs/theming.md`)
9. Troubleshooting / FAQ (notification daemon conflict, missing icons/fonts, brightness permissions)
10. Contributing, License, Acknowledgements (Quickshell, theme authors)

### 11.2 Other docs
`CONTRIBUTING.md` (dev setup with `nix develop`, running from source with `quickshell -p ./shell`, code style, how to add a module, how to add a theme, how to respect the design, commit convention), `CHANGELOG.md` (Keep a Changelog + SemVer), `docs/architecture.md` (state machine diagram, provider API), `docs/decisions.md` (decisions + design extrapolations), `CODE_OF_CONDUCT.md` (Contributor Covenant), issue & PR templates (PR template includes the "screenshot vs artboard" checkbox).

Style: concise, copy-pasteable commands, no marketing fluff, every code block tested. Screenshots in the docs come from the running shell, not from the design files.

---

## 12. Milestones (do them in order)

**M0 — Scaffolding.** Repo layout, flake with package + devShell + `nix run` launching a static island on every monitor, LICENSE, README skeleton, CI running `nix flake check`.
*Done when:* `nix run .` shows the Idle island shape from the design on every monitor; clicks outside it pass through.

**M1 — Core.** `Tokens` and `Theme` encoded from the Theme tokens artboard (Catppuccin Mocha + `material-default`), `Config` (defaults, merge, validation, live reload), `IslandState` with the Idle provider.
*Done when:* Idle matches its artboard; editing config.json or a theme file updates the island live without restart; invalid config never crashes.

**M2 — Morphing.** Motion tokens, compact/expanded forms, animated transitions, input handling, priority + transient/persistent logic, Volume and Brightness OSD.
*Done when:* Idle → OSD → Idle matches the design's motion and timing; rapid repeated changes don't flicker.

**M3 — States.** Every remaining state from the Island states artboard (media, notification, charging, low battery, split bubble…), workspaces (Hyprland).
*Done when:* each state matches its artboard, disables cleanly when its service is unavailable, and priorities behave as designed.

**M4 — Dashboard & Launcher.** Both views exactly as drawn, with keyboard navigation and IPC toggles.
*Done when:* every element of both artboards works with real data.

**M5 — Themes.** All built-in themes, user themes dir, `extends`, check-themes script in CI, animated theme switching.
*Done when:* every theme passes schema + contrast checks; screenshot of each in `docs/assets/`.

**M6 — Packaging & docs.** Home Manager module + systemd service, NixOS module, install.sh, full README + docs, examples, demo GIF.
*Done when:* a fresh NixOS/HM user can install from the README alone; a fresh Arch user can install with install.sh; tag `v0.1.0`.

---

## 13. Definition of done (every PR/commit series)
- [ ] `nix flake check` passes (build, lint, format, schemas, HM eval).
- [ ] Runs with `nix run .` on Hyprland without QML warnings in the log.
- [ ] UI matches the design artboards (screenshot vs artboard in the PR).
- [ ] No hardcoded visual values outside `core/`; all of them come from the design.
- [ ] Config/theme changes reflected in schema, example, docs, HM module, CHANGELOG.
- [ ] New user-visible behaviour documented in README or `docs/`.
- [ ] `docs/decisions.md` updated for every decision or design extrapolation.
