# Decisions

Choices that neither the design nor `AGENTS.md` settles, and places where the
design was extrapolated. One entry each: context, decision, why.

## 2026-12-05 · `m3` prefix on colour roles in QML

- **Context:** QML reads any property named `on` + capital letter as a signal
  handler, so `onPrimary`, `onSurface` and `onSurfaceVariant` cannot be
  properties of `Theme`.
- **Decision:** every colour role is exposed as `Theme.m3<role>`
  (`Theme.m3primary`, `Theme.m3onPrimary`…). Theme JSON files keep the plain
  Material 3 names (`primary`, `onPrimary`…).
- **Why:** one consistent rule for all roles, typed `color` properties (so
  colour changes can animate), and theme files stay standard MD3.

## 2026-12-05 · Install layout mirrors the repository

- **Context:** `AGENTS.md` §10.1 says the package runs
  `quickshell -p $out/share/material-morph-shell`, with `shell/`, `themes/`
  and `schema/` copied there.
- **Decision:** the three folders are installed side by side under
  `$out/share/material-morph-shell/` and the wrapper runs
  `quickshell -p $out/share/material-morph-shell/shell`.
- **Why:** the shell finds its themes at `shellDir/../themes` both when
  installed and when run from a checkout with `quickshell -p ./shell`, with no
  environment variable or path switch.

## 2026-12-05 · Fonts added on top of the system fontconfig

- **Context:** the wrapper must make the design's fonts available, but
  replacing `FONTCONFIG_FILE` with a fonts-only file would hide the user's own
  fonts (emoji, CJK) from notifications and the launcher.
- **Decision:** the wrapper's `FONTCONFIG_FILE` includes
  `/etc/fonts/fonts.conf` (which in turn includes the user's config) and adds
  the Roboto Flex and Roboto Mono directories.
- **Why:** design fonts are guaranteed, and every font the user already has
  keeps working.

## 2026-12-05 · The 1 px island ring is drawn outside the island

- **Context:** compact island states use `box-shadow: 0 0 0 1px
  surfaceContainerHigh`, which draws outside the box; a QML `border` draws
  inside.
- **Decision:** the ring is a separate rectangle 1 px larger on every side,
  behind the island. The island itself keeps the artboard's exact size
  (340 × 40 for Idle).
- **Why:** pixel-faithful to the artboard.

## 2026-12-05 · qmllint: `uncreatable-type` disabled

- **Context:** Quickshell builds `PanelWindow` through a factory, so its
  qmltypes mark it uncreatable and qmllint warns on every use.
- **Decision:** `scripts/qmllint.sh` disables that one category and fails on
  any other warning (`--max-warnings 0`).
- **Why:** keeps the lint check strict without a permanent false positive.
