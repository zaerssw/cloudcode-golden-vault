# Magic & Energy Charge Audio (Pitch Sweep + Release)

Build tension cleanly across windup → peak hold → explosive release using paired looping layers and a snappy transient.

## 3-Stage Charge Recipe
1. **Harmonic Hum (Loop)** — `Looped = true`, parented to caster hand/weapon `Attachment`:
   - Start `Volume = 0.05`, `PlaybackSpeed = 0.65`.
   - Tween over charge time (`0.6–1.6s`) to `Volume = 0.45`, `PlaybackSpeed = 1.45` (`Enum.EasingStyle.Quad`, `Enum.EasingDirection.In`).
   - Optional: attach `EqualizerSoundEffect` (`HighGain` sweeping `-12 -> +3`) for spectral brightening.
2. **Rising Shimmer / Whine (Loop)** — offset harmonic:
   - Start `Volume = 0.00`, `PlaybackSpeed = 0.85` → sweep to `Volume = 0.30`, `PlaybackSpeed = 1.80`.
   - Keeps top-end sparkle readable above busy combat beds.
3. **Peak Lock + Release Transient** — one-shot (`Looped = false`):
   - At full charge, drop loops quickly (`0.06s` fade) **1 frame before** firing release burst so the transient pops cleanly!
   - Release boom: `Volume = 0.70`, `PlaybackSpeed = 0.90–1.05` (larger spell = lower speed).

## Spatial `RollOff` Presets for Magic
| Spell Tier | `RollOffMode` | `RollOffMinDistance` | `RollOffMaxDistance` |
|---|---|---:|---:|
| Self buff / minor cast | `InverseTapered` | `6` | `45` |
| Standard fireball / bolt | `InverseTapered` | `12` | `140` |
| Ultimate / arena beam | `InverseTapered` | `28` | `320` |

*Always parent 3D charge `Sound` objects to an `Attachment` on the casting `Part` (never set `.Position` or `.CFrame` on `Sound`).*

## Luau Charge Sweep Controller
```lua
local TweenService = game:GetService("TweenService")

local function startEnergyCharge(
    emitterAttach: Attachment,
    loopSoundId: string,
    duration: number,
    group: SoundGroup?
): (Sound, () -> ())
    local s = Instance.new("Sound")
    s.SoundId = loopSoundId -- supply verified Marketplace/built-in sound
    s.SoundGroup = group
    s.Looped = true
    s.Volume = 0.05
    s.PlaybackSpeed = 0.65
    s.RollOffMode = Enum.RollOffMode.InverseTapered
    s.RollOffMinDistance = 12
    s.RollOffMaxDistance = 140
    s.Parent = emitterAttach
    s:Play()

    local rise = TweenService:Create(s,
        TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
        { Volume = 0.45, PlaybackSpeed = 1.45 }
    )
    rise:Play()

    local function stopAndRelease()
        rise:Cancel()
        local fade = TweenService:Create(s,
            TweenInfo.new(0.06, Enum.EasingStyle.Linear),
            { Volume = 0 }
        )
        fade:Play()
        fade.Completed:Once(function()
            s:Stop()
            s:Destroy()
        end)
    end
    return s, stopAndRelease
end
```
*Cancel & fade cleanly if the player is stunned or unequips mid-charge — never leave orphaned looping sounds!*
