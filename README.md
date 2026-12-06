# FlyUI v1.4.1

Client-side Luau for executors: fly (WASD), invis, god mode, ESP. No game-specific remotes or paths — only `Players.LocalPlayer`, `Character`, `Camera`.

## Load

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/LoopXCodeReal/fly-ui-4k7d/refs/heads/main/main.lua"))()
```

`main.lua` is a loader. It downloads the build, falls back to the jsDelivr mirror when GitHub raw is blocked, and surfaces download / compile / runtime failures through `warn` instead of dying silently.

## Controls

| Key | Action |
| --- | --- |
| `F` | fly on / off |
| `I` | invis on / off |
| `G` | god mode on / off |
| `V` | ESP on / off |
| `WASD` | move, while flying |
| `Space` / `Ctrl` | up / down |

## Files

| File | Purpose |
| --- | --- |
| `main.lua` | loader, use this URL |
| `Fly_WASD_AllMaps_UI.lua` | minified build, 1 line, 36,359 bytes |
| `Fly_WASD_AllMaps_UI.readable.lua` | identical code, 1,399 lines |
| `Fly_WASD_AllMaps_UI.tests.lua` | self-test harness, Studio Play mode |

## Limits

God mode and invis are client-side. A server that applies damage authoritatively and replicates it can still kill you; a game that reads its own hitbox data can still detect you. The generic layer (query/touch masking, display stripping, proximity suppression, `TakeDamage` / `BreakJoints` / `ChangeState(Dead)` blocking) covers what a client is able to cover.
