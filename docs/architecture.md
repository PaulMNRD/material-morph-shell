# Architecture

```
shell/
├── shell.qml        entry point: providers + one Island per screen
├── core/            singletons and base types (only place with raw design values)
│   ├── Config       config.json → merged, validated settings (live)
│   ├── Theme        active theme → colour roles (live)
│   ├── Tokens       shape, type, size, spacing (and later motion) tokens
│   ├── Icons        SVG path data of the design's icons
│   ├── IslandState  picks the provider that owns the island
│   ├── IslandProvider  base type of a provider
│   └── IslandForm   base type of a provider's view
├── island/Island    the layer-shell surface and the morphing container
├── modules/<name>/  Provider.qml (logic) + Compact.qml / Expanded.qml (views)
├── components/      reusable widgets (Icon, StyledText, …)
└── services/        system wrappers (Compositor, Network, Battery, …)
```

## Data flow

```mermaid
flowchart LR
    cfg[config.json] --> Config
    schema[config.schema.json] -- defaults --> Config
    themefile[theme JSON] --> Theme
    Config -- theme id --> Theme
    Config --> Tokens
    services --> providers[Providers]
    Config --> providers
    providers -- register --> IslandState
    IslandState -- current --> Island
    Theme --> Island
    Tokens --> Island
```

## State machine

`IslandState.current` is the **enabled, active provider with the highest
priority**; on a tie, the most recently activated one wins. `idle` is always
active at priority 0, so the island always has something to show.

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> Media: player starts
    Media --> Idle: player stops
    Idle --> OSD: volume / brightness change
    Media --> OSD
    OSD --> Previous: timeout
    Idle --> Notification
    Media --> Notification
    OSD --> Notification
    Notification --> Previous: timeout
```

Default priorities: Notification (40) › Low battery (35) › OSD (30) ›
Charging (25) › Media (20) › Idle (0). The split bubble (screen recording) sits
beside the island and takes no part in this order.

## The morph

`island/Island.qml` holds two `FormSlot`s. When the provider (or its form)
changes, the current slot fades out (100 ms) and the other loads the new
form, then fades and scales in from 0.92 (200 ms, starting 150 ms in). At
the same time the island animates its width, height and radius to the new
form's `implicitWidth`, `implicitHeight` and `islandRadius`: `Tokens.motion
.shrink` (350 ms) when the area decreases, `grow` (450 ms) otherwise. A new
change during a morph retargets it from the current size.

The layer surface spans the screen width and is only resized before a grow or
after a shrink; the input mask follows the island.

Transient providers call `trigger()` on each event: it takes the island, or
restarts the countdown (`timeout`) if already holding it. The countdown pauses
while the pointer is on the island. Wheel events go to the current provider's
`scrolled(steps)` signal.

## Provider API

A provider is an `IslandProvider` (`core/IslandProvider.qml`), instantiated
once in `shell.qml`. It registers itself with `IslandState`.

| Property | Type | Meaning |
|---|---|---|
| `providerId` | string | Unique name, e.g. `"idle"` (`id` is reserved in QML). |
| `enabled` | bool | `false` when disabled in config or its service is missing. |
| `active` | bool | `true` while it wants the island. |
| `priority` | int | Higher wins. Defaults come from the design, overridable in config. |
| `kind` | `IslandProvider.Kind` | `Persistent`, `Transient` (released after `timeout`) or `User` (opened and closed explicitly). |
| `timeout` | int (ms) | Transient providers only. |
| `compactComponent` / `expandedComponent` | Component | Views; each root is an `IslandForm`. The expanded form shows after hovering `island.expandOnHoverDelayMs`, until the pointer leaves. |
| `trigger()` | function | Transient: take the island or restart the countdown. |
| `scrolled(steps)` | signal | Wheel over the island while this provider shows. |

An `IslandForm` sets its `implicitWidth` / `implicitHeight` (the island takes
that size), and may set `islandRadius` (defaults to the full shape, half the
height) and `outlined` (the 1 px ring, default on). The island sets its
`screen`.

With `island.monitors = "all"` and `island.transientsOnFocusedOnly`,
islands on other monitors show `IslandState.currentPersistent` instead of
`current`.

### Split providers

A `SplitProvider` (`core/SplitProvider.qml`) offers a live activity for the
bubble beside the island: `providerId`, `enabled`, `active`, `component` (the
bubble content) and a `clicked` signal. `IslandState.split` is the first
enabled, active one; at most one bubble shows.

### Forms that change the island

Besides its size and radius, a form can set `islandColor` (Low battery turns
the island `error`), `outlined` (the 1 px ring) and `wantsKeyboard` (the island
takes keyboard focus while true, e.g. a notification reply). A transient
provider can set `pinned` to hold the island until handled.

### Adding a module

1. `modules/<name>/Provider.qml`: an `IslandProvider` with its logic.
2. `modules/<name>/Compact.qml` (and `Expanded.qml`): `IslandForm`s drawn
   exactly as the artboard, using `Theme`, `Tokens` and `Icons` only.
3. Instantiate the provider in `shell.qml`.
4. Its settings: schema, example, `docs/configuration.md`, CHANGELOG.
