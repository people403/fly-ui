# FlyUI v1.5.1

Client-side Luau for executors: fly (WASD), invis, god mode, ESP. No game-specific remotes or paths - only `Players.LocalPlayer`, `Character`, `Camera`.

## Load

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/people403/fly-ui/main/main.lua"))()
```

`main.lua` downloads the build, falls back to the jsDelivr mirror when GitHub raw is blocked, and surfaces download / compile / runtime failures through `warn`.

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
| `main.lua` | loader (use this URL) |
| `Fly_WASD_AllMaps_UI.lua` | minified build, 1 line |
| `Fly_WASD_AllMaps_UI.readable.lua` | readable source |
| `Fly_WASD_AllMaps_UI.tests.lua` | self-test harness, Studio Play mode |

## Notes (v1.5.1)

- Fix fokus: hotkey tidak lagi digate oleh `gameProcessed` (yang bisa ditelan panel sendiri). Gate diganti `UserInputService:GetFocusedTextBox()`; drag/slider di-reset saat window lepas fokus.
- Fix freeze (v1.5.0): hook `__namecall` dipasang aman (raw original diambil sebelum hook, depth guard, reuse via `getgenv().__FlyUIGodHooks`, tanpa hook `__newindex`), loop invis/proximity di-throttle.

## Limits

God mode and invis are client-side. A server that applies damage authoritatively and replicates it can still kill you; a game that reads its own hitbox data can still detect you. The generic layer (query/touch masking, display stripping, proximity suppression, `TakeDamage` / `BreakJoints` / `ChangeState(Dead)` blocking) covers what a client is able to cover.
