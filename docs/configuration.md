# Configuration

Material Morph Shell reads one JSON file:

```
$XDG_CONFIG_HOME/material-morph-shell/config.json   # usually ~/.config/material-morph-shell/config.json
```

- **Every key is optional.** An empty file, or no file at all, gives exactly the design.
- **Live reload.** Saving the file applies it at once; no restart.
- **Mistakes never crash the shell.** An unknown key is ignored, a key with a
  wrong type or value falls back to its default, and a file that is not valid
  JSON keeps the last good settings. Each problem is logged once, for example:

  ```
  WARN qml: [config] island.shadow: expected boolean, got "yes"; using the default (true)
  ```

Start from the example, which also gives your editor autocompletion through `$schema`:

```sh
mkdir -p ~/.config/material-morph-shell
cp examples/config.json ~/.config/material-morph-shell/config.json
```

The contract is [`schema/config.schema.json`](../schema/config.schema.json);
the shell reads its defaults from it.

## Keys

| Key | Type | Default | Description |
|---|---|---|---|
| `theme` | string | `"catppuccin-mocha"` | Theme id, or a path to a theme JSON file. See [theming.md](theming.md). |
| `island.monitors` | `"all"` \| `"focused"` \| string[] | `"all"` | Monitors that show an island; a list holds output names such as `["DP-1"]`. |
| `island.transientsOnFocusedOnly` | boolean | `true` | With `monitors = "all"`, show notifications and OSDs on the focused monitor only. |
| `island.expandOnHoverDelayMs` | integer, 0–5000 | `300` | How long the pointer rests on the island before it expands. |
| `island.shadow` | boolean | `true` | Drop shadow under the expanded island. |
| `font.family` | string | `"Roboto Flex"` | Font family for all island text. |
| `font.scale` | number, 0.5–3 | `1` | Multiplier applied to every text size. |
| `animations.enabled` | boolean | `true` | `false` makes every transition instant. |
| `animations.speed` | number, > 0, ≤ 10 | `1` | Duration multiplier: `2` is twice as slow, `0.5` twice as fast. |
| `modules.idle.clockFormat` | string | `"HH:mm"` | [Qt date/time format](https://doc.qt.io/qt-6/qml-qtqml-qt.html#formatDateTime-method), e.g. `"h:mm AP"`. |
| `modules.media.enabled` | boolean | `true` | Show the media state while an MPRIS player plays. |
| `modules.media.priority` | integer, 1–1000 | `20` | Higher priorities interrupt lower ones. Defaults: Notification 40 › Low battery 35 › OSD 30 › Charging 25 › Media 20 › Idle 0. |
| `modules.media.preferredPlayers` | string[] | `[]` | MPRIS player names to prefer, in order, e.g. `["spotify", "mpv"]`. |
| `modules.notifications.enabled` | boolean | `true` | Show notifications in the island. |
| `modules.notifications.priority` | integer, 1–1000 | `40` | |
| `modules.notifications.timeoutMs` | integer, 500–60000 | `5000` | How long a notification shows, unless hovered. |
| `modules.notifications.doNotDisturb` | boolean | `false` | Start with Do not disturb on. |
| `modules.osd.enabled` | boolean | `true` | Volume and brightness OSD. |
| `modules.osd.priority` | integer, 1–1000 | `30` | |
| `modules.osd.timeoutMs` | integer, 200–10000 | `1500` | How long the OSD holds after the last change. |
| `modules.battery.enabled` | boolean | `true` | Charging and low-battery states. |
| `modules.battery.lowThreshold` | integer, 1–100 | `15` | Percentage at or below which the island turns red. |
| `modules.battery.lowPriority` | integer, 1–1000 | `35` | Priority of the Low battery state. |
| `modules.battery.chargingPriority` | integer, 1–1000 | `25` | Priority of the Charging state. |
| `modules.battery.chargingTimeoutMs` | integer, 500–60000 | `3000` | How long the Charging state shows after plugging in. |
| `modules.recording.enabled` | boolean | `true` | Split bubble while the screen is captured (Hyprland). |
| `modules.recording.stopCommand` | string[] | `["pkill", "-INT", "wf-recorder\|wl-screenrec\|gpu-screen-rec"]` | Run when the bubble is clicked; `[]` does nothing. |
| `modules.launcher.enabled` | boolean | `true` | |
| `modules.launcher.modes` | string[] of `apps`, `windows`, `clipboard`, `emoji`, `run` | all five | Launcher modes, in tab order. |
| `modules.dashboard.enabled` | boolean | `true` | |
| `modules.dashboard.tiles` | string[] of `wifi`, `bluetooth`, `dnd`, `nightlight` | all four | Quick-setting tiles, in order. |

The `idle` module has no `enabled` or `priority`: it is the fallback and is
always there.

> Not used yet: `island.shadow` and the `launcher` and `dashboard` modules;
> they are read by the views that land in M4.

## Environment

| Variable | Default | Description |
|---|---|---|
| `QSG_USE_SIMPLE_ANIMATION_DRIVER` | `1` | Set by the shell so animations last exactly as designed on high-refresh monitors. Export `0` to use Qt's vsync-based driver. |
