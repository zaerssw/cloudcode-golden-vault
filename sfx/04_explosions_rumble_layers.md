# Explosions, Rumble Layers & Distance Delay

Massive impacts feel huge when sub-bass weight, crackle transient, and debris tail are separated in time and attenuated realistically by distance.

## 4-Layer Explosion Stack
| Layer | Role | Timing Offset | `PlaybackSpeed` | `Volume` | Notes |
|---|---|---:|---:|---:|---|
| **1. Crack / Snap** | High-end initial pop | `0.00s` | `1.05–1.25` | `0.55` | Pierces mix immediately |
| **2. Sub Boom** | Low-end chest punch | `0.00–0.02s` | `0.55–0.75` | `0.72` | Heavy `LowGain` EQ; pitch down built-in blast |
| **3. Roar / Body** | Mid fireball wash | `0.04s` | `0.85–1.02` | `0.58` | Verified blast clip (`impact_explosion_03.mp3`*) |
| **4. Debris Tail** | Falling rock/sparks | `0.22–0.50s` | `0.85–1.15` | `0.38` | Stagger 1–2 delayed pops |

*\*Built-in `rbxasset://sounds/impact_explosion_03.mp3` — verify `Sound.IsLoaded` in target Studio build; substitute owned Marketplace blasts for shipped games.*

## Distance-Based Acoustic Delay & Attenuation
Simulate speed of sound cleanly on client (`1 stud ≈ 0.28m`, tuned exaggerated gameplay speed **`~500–700 studs/s`** so distant blasts still feel snappy):
- `dist = (cameraPos - blastPos).Magnitude`
- `delaySec = math.clamp(dist / 600, 0, 1.2)` (0ms close; 0.5s at 300 studs; capped at 1.2s)
- **Distance-aware brightness**: Far explosions lose highs faster than lows. Apply `EqualizerSoundEffect`:
  - `farAlpha = math.clamp((dist - 40) / 360, 0, 1)`
  - `HighGain = -18 * farAlpha` (muffled distant boom)
  - `MidGain = -6 * farAlpha`
  - `LowGain = 3 * (1 - farAlpha * 0.4)` (sub rumble carries farthest)
- **Spatial rolloff**: `RollOffMode = Enum.RollOffMode.InverseTapered`, `RollOffMinDistance = 25–45`, `RollOffMaxDistance = 400–700`.

## Compact Client Blast Helper (Luau)
```lua
local Debris = game:GetService("Debris")

local function playDistanceBlast(
    originPart: BasePart,
    soundId: string,
    group: SoundGroup?,
    maxDist: number?
)
    local cam = workspace.CurrentCamera
    local dist = if cam then (cam.CFrame.Position - originPart.Position).Magnitude else 0
    local limit = maxDist or 450
    if dist > limit then return end

    local delaySec = math.clamp(dist / 600, 0, 1.0)
    local far = math.clamp((dist - 40) / (limit * 0.8), 0, 1)

    task.delay(delaySec, function()
        if not originPart.Parent then return end
        local s = Instance.new("Sound")
        s.SoundId = soundId
        s.SoundGroup = group
        s.Volume = math.clamp(0.75 * (1 - far * 0.35), 0.12, 0.80)
        s.PlaybackSpeed = math.clamp(0.78 - far * 0.12, 0.55, 0.90)
        s.RollOffMode = Enum.RollOffMode.InverseTapered
        s.RollOffMinDistance = 30
        s.RollOffMaxDistance = limit
        local eq = Instance.new("EqualizerSoundEffect")
        eq.HighGain = -18 * far
        eq.MidGain = -6 * far
        eq.Parent = s
        s.Parent = originPart
        s:Play()
        Debris:AddItem(s, 5)
    end)
end
```
*Server fires a `RemoteEvent` with blast `Vector3`; each client hosts a tiny anchored `Attachment` part (`CanCollide = false`, `CanQuery = false`, `CanTouch = false`) and runs `playDistanceBlast` locally.*
