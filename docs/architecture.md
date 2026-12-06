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

Default priorities: Notification (40) › OSD (30) › Media (20) › Idle (0).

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
| `compactComponent` / `expandedComponent` | Component | Views; each root is an `IslandForm`. |

An `IslandForm` sets its `implicitWidth` / `implicitHeight` (the island takes
that size) and may set `islandRadius` (defaults to the full shape, half the
height). The island sets its `screen`.

### Adding a module

1. `modules/<name>/Provider.qml`: an `IslandProvider` with its logic.
2. `modules/<name>/Compact.qml` (and `Expanded.qml`): `IslandForm`s drawn
   exactly as the artboard, using `Theme`, `Tokens` and `Icons` only.
3. Instantiate the provider in `shell.qml`.
4. Its settings: schema, example, `docs/configuration.md`, CHANGELOG.
