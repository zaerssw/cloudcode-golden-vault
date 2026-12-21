# SFX Principles, Layering & Mixing (`Sound` / `SoundGroup`)

Build punchy, clutter-free Roblox audio without clipping or invented asset IDs.

## 3-Layer Sound Architecture
Every signature SFX stacks 3 distinct frequency/time layers:
1. **Transient** (`0–80ms`, crisp high-mid attack): Click, crack, blade ping, snap — sells instant responsiveness.
2. **Body** (`50–400ms`, mid/low-mid weight): Thump, whoosh, energy core, crunch — carries character & power.
3. **Tail** (`250ms–3s`, low rumble/decay/echo): Debris, reverb wash, hum fade — glues the event to space.

## `SoundGroup` Mixing Hierarchy (Zero Clipping)
Parent groups inside `SoundService`; route every `Sound.SoundGroup` to a leaf bus:
- `Master` (`Volume = 1.0`) — add `CompressorSoundEffect` (`Threshold = -6`, `Ratio = 4`) to guard peaks.
  - `SFX` (`Volume = 0.75`): impacts, combat, explosions, world.
  - `Ambience` (`Volume = 0.35`): loops, wind, water, zone beds.
  - `UI` (`Volume = 0.50`): crisp hover, click, confirm, deny.
  - `Music` (`Volume = 0.30`): duck `-40%` briefly during big boss cues.

**Gain Staging**: Peak SFX `Volume = 0.4–0.75` (never stack 3 layers at `1.0`). Lower each layer `0.15–0.25` when stacking > 2 simultaneous sounds. Always verify zero distortion at 5+ overlapping hits.

## Placement Rule (CRITICAL)
`Sound` has **NO `Position` or `CFrame` property**.
- **3D Spatial SFX**: Parent `Sound` inside a `BasePart` or `Attachment` in `Workspace`.
- **2D UI / Global SFX**: Parent `Sound` to `SoundService` (or a dedicated `Folder` in `SoundService`).

## Built-In `rbxasset://sounds/` Reference (Honest Status)
Never invent `rbxassetid://` IDs. Built-in files may shift across updates — test `Sound.IsLoaded` or use owned Marketplace audio for shipping.

| Path (`rbxasset://sounds/...`) | Role | Verification Status |
|---|---|---|
| `action_footsteps_plastic.mp3` | Hard surface steps | Common default char sound |
| `action_jump.mp3` / `action_jump_land.mp3` | Jump / land thud | Common default char sound |
| `action_swim.mp3` / `impact_water.mp3` | Water loop / splash | Common default char sound |
| `action_get_up.mp3` | Ragdoll / recover | Common default char sound |
| `impact_explosion_03.mp3` | Heavy impact / blast | Widely present; test `IsLoaded` |
| `action_falling.ogg` *(or `.mp3`)* | Wind fall loop | **Uncertain ext**: docs list `.mp3`; some packs use `.ogg` |
| `button.wav` / `clickfast.wav` | UI click / deny | Legacy UI: test `IsLoaded` |
| `switch.wav` / `snap.mp3` | UI toggle / snap | Legacy UI: test `IsLoaded` |

## Legacy `Sound` vs Modular Audio API
Core props: `SoundId`, `Volume`, `PlaybackSpeed`, `TimePosition`, `Looped`, `SoundGroup`, `RollOffMode`, `RollOffMinDistance`, `RollOffMaxDistance`, `IsLoaded`, `TimeLength`.
- Roblox discourages legacy `Sound`/`SoundGroup` for new work; prefer `AudioPlayer -> Wire -> AudioEmitter` (3D, `AcousticSimulationEnabled`; `SimulationFidelity` deprecated) or `AudioDeviceOutput` (2D) + `AudioListener` + `AudioCompressor` ducking. `HelperKit.spatialSound` is a legacy-compatible quick helper.
