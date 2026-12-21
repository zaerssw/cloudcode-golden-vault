# Ambience, UI Audio & Spatial `RollOff` Presets

Clean spatial attenuation, seamless ambient zone crossfades, and crisp zero-fatigue UI feedback.

## `Enum.RollOffMode` & Distance Presets
Default to **`Enum.RollOffMode.InverseTapered`** (realistic falloff that cleanly reaches `0` at `RollOffMaxDistance` instead of lingering forever like `Inverse`).

| Sound Category | `RollOffMode` | `RollOffMinDistance` | `RollOffMaxDistance` | Typical `Volume` |
|---|---|---:|---:|---:|
| UI / notifications (2D) | *Parent to `SoundService`* | — | — | `0.25–0.45` |
| Footsteps / foliage | `InverseTapered` | `6` | `55` | `0.22–0.38` |
| Torch / campfire / water | `InverseTapered` | `8` | `75` | `0.25–0.40` |
| Sword hit / parry | `InverseTapered` | `10` | `120` | `0.48–0.70` |
| Spells / gunfire | `InverseTapered` | `14` | `180` | `0.50–0.72` |
| Explosions / boss roar | `InverseTapered` | `30` | `450` | `0.65–0.80` |

## Ambient Zone Crossfade (No Pops)
Keep ambient beds in `SoundService` (`Looped = true`, `SoundGroup = Ambience`). On zone change, tween **outgoing → `0`** and **incoming → `targetVol`** simultaneously over `1.5–3.0s` (`Enum.EasingStyle.Sine`, `InOut`).
```lua
local TweenService = game:GetService("TweenService")
local activeAmbient: Sound? = nil

local function crossfadeAmbience(nextSound: Sound, targetVol: number, fadeSec: number?)
    if activeAmbient == nextSound then return end
    local info = TweenInfo.new(fadeSec or 2.0, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
    if activeAmbient then
        local prev = activeAmbient
        local outTw = TweenService:Create(prev, info, { Volume = 0 })
        outTw.Completed:Once(function()
            if activeAmbient ~= prev then prev:Stop() end
        end)
        outTw:Play()
    end
    activeAmbient = nextSound
    nextSound.Looped = true
    if not nextSound.IsPlaying then
        nextSound.Volume = 0
        nextSound:Play()
    end
    TweenService:Create(nextSound, info, { Volume = targetVol }):Play()
end
```
*Randomize `TimePosition` (`math.random() * s.TimeLength`) across shared loops to avoid phasing. Staff rule: **`>= 15s`** ambient loops (`6-10s` steady hums) with zero-crossing edits to prevent loop clicks.*

## Crisp UI Audio Specs (`SoundService`, 2D)
| Interaction | Duration | `Volume` | `PlaybackSpeed` | Feel |
|---|---|---:|---:|---|
| Hover tick | `25–50ms` | `0.16–0.22` | `1.15–1.25` | Subtle, never loud |
| Click / tap | `50–80ms` | `0.30–0.38` | `1.00–1.06` | Tight transient |
| Confirm / buy | `150–300ms` | `0.38–0.48` | `1.00–1.10` | Bright upward feel |
| Cancel / back | `90–140ms` | `0.28–0.35` | `0.85–0.92` | Lower, softer snap |
| Error / deny | `120–180ms` | `0.32–0.40` | `0.78–0.85` | Dull thud/buzz |

*Legacy built-in UI candidates (`rbxasset://sounds/button.wav`, `clickfast.wav`, `switch.wav`, `snap.mp3`) — test `Sound.IsLoaded` in Studio; replace with owned Marketplace clips before release. Always keep a `0.03s` hover debounce so sliding across grid buttons stays clean.*
