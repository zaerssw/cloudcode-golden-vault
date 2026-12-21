# Modern Modular Audio API (Replacing Legacy `Sound`)

Use Roblox's modular Audio API for all new audio graphs. Legacy `Sound` and `SoundGroup` are discouraged for new systems (keep `HelperKit.spatialSound` only for quick legacy compatibility). **Never invent `rbxassetid://` digits.**

## Core Signal Graph
Connect nodes explicitly using `Wire` (`SourceInstance` -> `TargetInstance`):
- **3D World Audio**: `AudioPlayer` -> `Wire` -> (`AudioFader` / `AudioEqualizer` / `AudioCompressor`) -> `AudioEmitter` (parented inside a `BasePart` or `Attachment` in `Workspace`).
- **2D UI / Global Audio**: `AudioPlayer` -> `Wire` -> `AudioFader` -> `AudioDeviceOutput` (in `SoundService`).
- **Listener**: Place **one** `AudioListener` on `Workspace.CurrentCamera` (or player head/root), wired straight into `AudioDeviceOutput` so all `AudioEmitter`s spatialize into players' ears.

## Key Spatial & Processing Properties
| Node | Key Properties / Guardrails |
|---|---|
| `AudioPlayer` | `Asset` (string URI), `Volume`, `PlaybackSpeed`, `Looping`, `:Play()` / `:Stop()` |
| `AudioEmitter` | `AcousticSimulationEnabled = true`, `AudioInteractionGroup`, `SetDistanceAttenuation(curve)` |
| `AudioFader` | Bus master gain (`Volume = 0..1` linear scalar; replaces `SoundGroup.Volume`) |
| `AudioEqualizer` | `LowGain`, `MidGain`, `HighGain` (carve mud from ambience/explosions) |
| `AudioCompressor` | `Threshold`, `Ratio`, `Attack`, `Release`, `Sidechain` pin for ducking! |

> **Deprecation Note**: `SoundService.SimulationFidelity` is deprecated—control acoustics on `AudioEmitter.AcousticSimulationEnabled`.

## Sidechain Ducking & Loop Rules
- **Ducking**: Feed the SFX/Voice `AudioFader` into `AudioCompressor`'s `"Sidechain"` target pin on the Music bus (`Threshold = -18`, `Ratio = 5`, `Attack = 0.02`, `Release = 0.35`). Explosions/dialogue automatically dip music with zero tween glue.
- **Loop Lengths**: Ambient zone beds **>= 15s** (prevents listener fatigue); mechanical/magic hums **6-10s** with matched zero-crossing endpoints. Add slight `PlaybackSpeed` jitter (`0.95..1.05`) for repeated hits.

## Modular 3D Graph Helper (Luau)
```lua
local function wireNodes(src: Instance, dst: Instance, targetName: string?): Wire
    local w = Instance.new("Wire")
    w.SourceInstance = src
    w.TargetInstance = dst
    if targetName then
        w.TargetName = targetName
    end
    w.Parent = dst
    return w
end

local function create3DAudio(parent: BasePart | Attachment, assetUri: string, volume: number, loop: boolean)
    local player = Instance.new("AudioPlayer")
    player.Asset = assetUri
    player.Volume = math.clamp(volume, 0, 1)
    player.Looping = loop
    player.Parent = parent

    local emitter = Instance.new("AudioEmitter")
    emitter.AcousticSimulationEnabled = true
    emitter:SetDistanceAttenuation({ [0] = 1, [12] = 0.9, [60] = 0.25, [140] = 0 })
    emitter.Parent = parent

    wireNodes(player, emitter)
    return player, emitter
end
```
