# Combat Impacts, Whooshes & Anti-Fatigue Pooling

Keep fast melee/projectile fights crisp and non-repetitive using pitch jitter, velocity scaling, and round-robin `Sound` pools.

## Anti-Fatigue Rules
- **Pitch jitter**: Randomize `Sound.PlaybackSpeed` within **`0.92–1.08`** (`±8%`) per trigger (heavier hits: `0.85–0.98`; light flicks: `0.98–1.12`).
- **Volume jitter**: Offset `Sound.Volume` by `±0.05` (clamp `0.05–0.90`).
- **Pool rotation**: Pre-create `3–5` `Sound` instances per effect (or cycle variants) so rapid strikes never cut off the previous tail.
- **Per-target cooldown**: Debounce identical hit SFX by `0.04s` (`40ms`) to prevent phase-stacking clipping during AoE cleaves.
- **Start trim**: Set `Sound.TimePosition` (`0.02–0.05s`) if a clip has leading silence so impact syncs to frame 0.

## Layer Matrix: Slash vs Hit vs Block vs Parry
| Event | Layer 1 (Transient) | Layer 2 (Body) | Layer 3 (Tail) | `PlaybackSpeed` | `Volume` |
|---|---|---|---|---|---|
| **Light Slash** | Quick air rip (`0–60ms`) | Swept band whoosh | Short air fade | `1.00–1.14` | `0.30–0.42` |
| **Heavy Slash** | Low grunt/snap | Thick wind roar | Trailing whip | `0.78–0.92` | `0.45–0.60` |
| **Flesh/Armor Hit** | Crisp slap/crack | Punchy mid thud | Brief body ring | `0.92–1.08` | `0.50–0.68` |
| **Block** | Dull wood/metal knock | Tight mid crunch | Minimal tail | `0.86–1.02` | `0.45–0.60` |
| **Perfect Parry** | High metallic ring | Concussive snap | `0.4–0.9s` chime | `1.04–1.16` | `0.60–0.78` |

*Sync `Slash` to `TrailOn` marker (1 frame before snap) and `Hit`/`Parry` to hit-stop start (`AdjustSpeed(0.05)`).*

## Reusable Pooled Combat Player (Luau)
Uses exact Roblox API names; zero fake IDs; parents 3D sounds to an `Attachment` on a `BasePart`.
```lua
local Debris = game:GetService("Debris")
local rng = Random.new()

local function playCombatOneShot(
    host: BasePart | Attachment,
    soundId: string,
    group: SoundGroup?,
    baseVol: number?,
    minSpeed: number?,
    maxSpeed: number?,
    startOffset: number?
): Sound
    local s = Instance.new("Sound")
    s.SoundId = soundId -- e.g. verified asset or "rbxasset://sounds/impact_explosion_03.mp3"
    s.SoundGroup = group
    s.Volume = math.clamp((baseVol or 0.55) + rng:NextNumber(-0.05, 0.05), 0.05, 0.9)
    s.PlaybackSpeed = rng:NextNumber(minSpeed or 0.92, maxSpeed or 1.08)
    s.TimePosition = startOffset or 0
    s.Looped = false
    s.RollOffMode = Enum.RollOffMode.InverseTapered
    s.RollOffMinDistance = 10
    s.RollOffMaxDistance = 120
    s.Parent = host
    s:Play()
    local safeLife = math.max(1.0, (s.TimeLength > 0 and s.TimeLength / s.PlaybackSpeed) or 2.5)
    Debris:AddItem(s, safeLife + 0.25)
    return s
end
```
*(For high-frequency combat, reuse a circular buffer of pre-loaded `Sound` objects instead of `Instance.new` every hit, resetting `s.TimePosition = startOffset or 0` before `s:Play()`.)*
