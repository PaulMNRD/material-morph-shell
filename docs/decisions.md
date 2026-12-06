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

## 2026-12-06 · Two extra colour roles, from the artboards

- **Context:** the artboards use two colours that are not in the Theme tokens
  role list: `#7f849c` (Overlay 1) for workspaces that hold windows but are
  not focused, and `#bac2de` (Subtext 1) for notification body text and the
  subtitle of the selected launcher row.
- **Decision (maintainer):** follow the design, even where it strays from
  Material 3. Two roles are added: `workspaceOccupied` (`#7f849c`) and
  `supportingText` (`#bac2de`), named after what they colour. `onError`
  (`#11111b`, Crust) is added too: the low-battery pill and the power button
  put Crust on Red, and Material 3 names that role `onError`.
- **Why:** the reference theme must match the artboards exactly, and themes
  must name every colour the design uses.

## 2026-12-06 · Island corner radii follow each artboard

- **Context:** the Theme tokens artboard shows the expanded island as
  36 px on top and 28 px at the bottom, but the Dashboard and Launcher
  artboards draw 36 px on all four corners, and Media · hover and
  Notification draw 32 px.
- **Decision (maintainer):** the state artboards win. Tokens:
  `radius.islandExpanded` = 36 on every corner (Dashboard, Launcher),
  `radius.islandMedium` = 32 (Media · hover, Notification). Compact forms use
  the full shape (half their height).
- **Why:** each state then matches its own artboard pixel for pixel.

## 2026-12-06 · Config parsed with `FileView` + `JSON.parse`, not `JsonAdapter`

- **Context:** §8.1 asks for deep merge over defaults, a warning per unknown
  key and a fallback to the default per invalid key. `JsonAdapter` maps a file
  onto typed properties but neither reports unknown keys nor validates values.
- **Decision:** `Config` reads the file text with `FileView`
  (`watchChanges: true`), parses it with `JSON.parse`, and validates it
  against its defaults key by key. The same is done for themes.
- **Why:** every rule of §8.1 in one place, with clear warnings.

## 2026-12-06 · Idle content where the design is silent

- **Context:** the Idle artboard shows 5 workspace dots, a clock, a Wi-Fi icon
  and a battery percentage, on a laptop on Hyprland.
- **Decision:** the dots show workspaces 1–5, plus higher ones that exist;
  named and special workspaces are not shown. Without Hyprland the dots are
  hidden. With no battery the percentage is hidden; with no Wi-Fi connection
  the icon is hidden. The clock stays centred in the space between the parts that remain.
- **Why:** simplest reading of the artboard that degrades gracefully (§3.3).

## 2026-12-06 · `providerId` instead of `id`

- **Context:** §7.1 names a provider's identifier `id`, but `id` is reserved
  in QML.
- **Decision:** the property is `providerId`.
- **Why:** nearest name that compiles.

## 2026-12-06 · Island hidden until the theme is applied

- **Context:** the theme file is read asynchronously; until it arrives the
  colours are those of `material-default`, which would flash at startup.
- **Decision:** `Theme.ready` turns true once a theme (or the fallback) is
  applied; each island window is visible only from then on.
- **Why:** no wrong colours on the first frame, at the cost of a few
  milliseconds before the island appears.

## 2026-12-06 · Idle width follows its content

- **Context:** the Idle artboard is 340 px wide with its three groups spread
  by `space-between`. With a fixed width, a hidden group (no Wi-Fi, no
  battery) left a large empty space (maintainer feedback).
- **Decision:** the groups are laid out with a fixed gap,
  `Tokens.idle.groupGap` = 69.5 px, derived from the artboard so that its
  content (5 dots, "17:03", Wi-Fi + "78%" in Roboto Flex) still gives exactly
  340 × 40. A hidden group takes no space and the island shrinks; more
  workspaces make it grow.
- **Why:** the island stays tight around what it shows, which is what a
  dynamic island is for, and the artboard case is unchanged.
