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

## 2026-12-06 · When the island uses "grow" or "shrink"

- **Context:** the design defines Grow (450 ms, emphasized) and Shrink
  ("back to Idle", 350 ms, emphasized accelerate), but forms change size in
  other cases too (Volume OSD is narrower but taller than Idle; Idle changes
  width with its workspaces).
- **Decision:** a morph that reduces the island's area uses Shrink; any
  other uses Grow. A morph that starts while another runs continues from the
  current size.
- **Why:** covers "back to Idle" and every other case with one rule, and
  never jumps.

## 2026-12-06 · Content swap: both halves use the content-swap curve

- **Context:** the design gives one curve (0.05, 0.7, 0.1, 1) for the
  content swap, which has a 100 ms fade-out and a 200 ms fade + scale-in.
- **Decision:** both halves use it. The new form starts at 150 ms, so the two
  never overlap visibly.
- **Why:** one curve, as drawn.

## 2026-12-06 · Wall-clock animation driver

- **Context:** measured on a 180 Hz monitor, Qt's default animation driver
  played the 450 ms morph in about 410 ms (it advances by an estimated vsync
  interval). The curve was right; time ran ~10 % fast.
- **Decision:** `shell.qml` sets `QSG_USE_SIMPLE_ANIMATION_DRIVER=1` through
  `//@ pragma DefaultEnv` (overridable from the environment). Measured after:
  452 ms and 352 ms.
- **Why:** the design's timings are part of the design.

## 2026-12-06 · The island surface spans the screen width

- **Context:** resizing a layer surface on every animation frame is slow and
  can jitter the island's position by half a pixel.
- **Decision:** the surface is anchored left, right and top; the island is
  centred inside it. Its height is raised before a grow and lowered only once
  a shrink ends, so it never changes during a morph. The input mask still
  covers the island only.
- **Why:** smooth morphs, clicks still pass through everywhere else.

## 2026-12-06 · One OSD provider for volume and brightness

- **Context:** the design draws Volume OSD and Brightness OSD as two states
  of identical size.
- **Decision:** one transient provider, `osd`, with a `mode`. Switching from
  volume to brightness updates the content in place.
- **Why:** no swap animation between two forms of the same size; one
  priority and timeout in config (`modules.osd`).

## 2026-12-06 · Brightness changes are detected through udev

- **Context:** brightness keys usually run `brightnessctl` from the
  compositor, outside the shell; sysfs brightness files don't notify file
  watchers.
- **Decision:** the Brightness service listens to
  `udevadm monitor --subsystem-match=backlight` and re-reads the level with
  `brightnessctl` on each change. `udevadm` is optional: without it only
  changes made by scrolling on the OSD show (one warning).
- **Why:** works with users' existing key bindings, no polling, and no new
  hard dependency (udevadm ships with systemd).

## 2026-12-06 · Scrolling on the OSD changes the level

- **Context:** AGENTS.md §7.1 gives "scrolling volume keeps the OSD open" as
  an example; the design doesn't draw scrolling on the OSD.
- **Decision:** one wheel notch on the OSD changes the shown level by 5 %;
  each change restarts the 1.5 s hold. Providers get wheel events through
  `IslandProvider.scrolled(steps)`.
- **Why:** smallest reading of §7.1; 5 % matches common volume key steps.

## 2026-12-06 · Muted volume OSD

- **Context:** the design has no muted state.
- **Decision:** when muted, the icon is the volume icon with a cross (same
  stroke style) and the bar uses `onSurfaceVariant` instead of `primary`; the
  value still shows the level. Raising the volume by scrolling unmutes.
- **Why:** muting must be visible; this changes as little of the drawn OSD
  as possible.

## 2026-12-06 · Transient timers pause while hovered

- **Context:** the Notification artboard says "Collapses after 5 s unless
  hovered".
- **Decision:** every transient provider's countdown pauses while the
  pointer is on the island showing it, and restarts in full when the pointer
  leaves.
- **Why:** same rule for all transients, needed for notifications anyway.

## 2026-12-06 · Priority order of every state

- **Context:** the Island states artboard orders only Notification › OSD ›
  Media › Idle; Charging, Low battery and the recording bubble were unranked.
- **Decision (maintainer):** Notification › Low battery › OSD › Charging ›
  Media › Idle, with defaults 40 › 35 › 30 › 25 › 20 › 0. The battery module
  has two states, so it gets `lowPriority` and `chargingPriority` instead of
  one `priority`. The split bubble is a separate surface beside the island
  and is not ranked.
- **Why:** the order comes from the maintainer; the numbers leave room
  between states for users who reorder them.
