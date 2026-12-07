# FlyUI v1.7.6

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
| `N` | noclip on / off |
| `H` | speed mode on / off (walk speed) |
| `B` | anti-AFK on / off |
| `WASD` | move, while flying |
| `Space` / `Ctrl` | up / down |

## Files

| File | Purpose |
| --- | --- |
| `main.lua` | loader (use this URL) |
| `Fly_WASD_AllMaps_UI.lua` | minified build, 1 line |
| `Fly_WASD_AllMaps_UI.readable.lua` | readable source |
| `Fly_WASD_AllMaps_UI.tests.lua` | self-test harness, Studio Play mode |

## Notes (v1.7.6)

- Fix fokus: hotkey tidak lagi digate oleh `gameProcessed` (yang bisa ditelan panel sendiri). Gate diganti `UserInputService:GetFocusedTextBox()`; drag/slider di-reset saat window lepas fokus.
- Fix C stack overflow / "semua mode mati" (Real executor): hook `__namecall` global **dihapus**. Pada beberapa executor, "original" namecall yang disimpan ternyata trampoline yang masuk lagi ke hook ? rekursi C stack overflow dan meracuni semua namecall (HttpGet/UI/toggle ikut rusak). v1.7.6 pakai mode aman: `BreakJointsOnDeath`/`RequiresNeck`/state disable + `HealthChanged`/`StateChanged` + Heartbeat HP pin. Tidak ada metamethod hook.
- Penting: kalau kamu sudah menjalankan v1.4.1/v1.5.0/v1.5.1 di sesi yang sama, sesi itu sudah teracuni hook lama. **Rejoin server / restart executor** lalu load v1.7.6 saja.

## Limits

God mode and invis are client-side. A server that applies damage authoritatively and replicates it can still kill you; a game that reads its own hitbox data can still detect you. The generic layer (query/touch masking, display stripping, proximity suppression, `TakeDamage` / `BreakJoints` / `ChangeState(Dead)` blocking) covers what a client is able to cover.


## UI/UX v1.7.6

ESP uses a team-colored Highlight and a compact card with player name, HP percentage, health bar, and distance. When invisibility is enabled, ESP suppresses characters within the configured detector radius. God mode avoids global metamethod hooks on Real and uses humanoid state protection, joint/neck protection, damage-event recovery, and a heartbeat safety pin.
