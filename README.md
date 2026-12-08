# FlyUI v1.9.1

Client-side Luau for executors: fly (WASD), invis, god mode, ESP, noclip, walk speed, anti-AFK. No game-specific remotes or paths - only `Players.LocalPlayer`, `Character`, `Camera`, `RunService`.

## Load

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/people403/fly-ui/main/main.lua"))()
```

`main.lua` downloads the build pinned to the current tag, falls back to the jsDelivr mirror when GitHub raw is blocked, and surfaces download / compile / version-mismatch failures through `warn`.

Executor copy path for the loader file (`loader/Real.lua` in this repo):

| Executor | Folder |
| --- | --- |
| Real | `%LOCALAPPDATA%\Real\scripts` |
| Delta | `%LOCALAPPDATA%\Delta\scripts` |
| Wave | `%LOCALAPPDATA%\Wave\scripts` |
| Codex | `%LOCALAPPDATA%\Codex\scripts` |
| Solara | `%LOCALAPPDATA%\Solara\scripts` |
| Fluxus | `%LOCALAPPDATA%\Fluxus\scripts` |
| Synapse X | `%LOCALAPPDATA%\Synapse X\scripts` |
| AWP | `%LOCALAPPDATA%\AWP\scripts` |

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
| `M` | minimise / restore panel |
| `P` / `L` | save / load settings |
| `WASD` | move, while flying |
| `Space` / `Ctrl` | up / down |

Panel: header with version, close and minimise, search box that filters tabs and rows, tab rail, section headers, switch-dot rows, labelled sliders, status line, draggable body, mobile 44px floating toggle, `UIScale` clamped 0.75-1.15. Every row drives the real function, not a mirror flag.

The panel is the only opaque surface. `UICorner` does not clip children, so a filled band flush with the panel edge paints a square rectangle over the radius and reads as a black box behind the corners - the header and footer are transparent, the tint comes from a `UIGradient` on the panel itself, and the corner radius tweens to 23px when the panel collapses to its 46px pill.

## Files

| File | Purpose |
| --- | --- |
| `main.lua` | loader (use this URL) |
| `loader/Real.lua` | loader pinned to the release tag, for Real's scripts folder |
| `loader_mirror.lua` | same contract, jsDelivr first |
| `Fly_WASD_AllMaps_UI.lua` | build, comments stripped |
| `Fly_WASD_AllMaps_UI.readable.lua` | readable source, carries the test harness |
| `Fly_WASD_AllMaps_UI.tests.lua` | external harness, Studio Play mode |
| `VERSION` | release number, bumped with every tag |

## Self-test

`M.runTests()` inside the script (also `getgenv().__FlyUI.runTests()`), 14 checks: UI tree, collapse round trip, rounded shell, tab and search filter, sliders update state, fly drives the root, invis restores the rig, god pins health and restores flags, noclip restores collisions, ESP lifecycle, walk speed applies and restores, anti-afk on and off, settings round trip, keypress routes.

Live run on v1.9.1, Real, place 111605641107400: `14 passed, 0 failed`.

## Version history

| Version | Change |
| --- | --- |
| 1.9.1 | Rounded shell fix: header and footer no longer paint square bands over the panel radius (the black box behind the corners), dividers inset 1px, panel carries a vertical `UIGradient` instead, corner radius tweens 14 -> 23 into a true pill when collapsed. New `rounded shell` test asserts every painted surface under the panel has a `UICorner`. |
| 1.9.0 | Panel rebuilt from scratch: dark glass shell, tabs, search, section headers, switch rows, labelled sliders, toast API, mobile toggle, restart-safe teardown. Fixed the 1.8.8 setting locals declared after use, `afkIdleSeconds` typo, wrong collapse-size test, noclip collision clobbering, duplicate anti-AFK connection, mangled separators, god depth leak, unbounded character connections, hardcoded 220x292 layout. |
| 1.8.8 | Compact card UI, fixed setSpeed and drag wiring. |
| 1.8.7 | Reverted UI to the minimal LXC layout. |
| 1.8.6 | Loader `HttpGet` signature fix. |

## Limits

God mode and invis are client-side. A server that applies damage authoritatively and replicates it can still kill you; a game that reads its own hitbox data can still detect you. The generic layer (query/touch masking, display stripping, proximity suppression, health pin, state recovery) covers what a client is able to cover.

On Real the global `__namecall` hook is not installed - a saved "original" can be a trampoline back into the hook, which overflows the C stack and poisons every namecall. God mode runs on `BreakJointsOnDeath` / `RequiresNeck` / state disable plus `HealthChanged` / `StateChanged` recovery and a heartbeat HP pin. If an earlier version hooked this session, rejoin before loading 1.9.1.
