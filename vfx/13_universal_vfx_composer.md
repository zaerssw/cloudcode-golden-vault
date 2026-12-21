# Universal VFX Composer

Design any Roblox VFX from scratch—spells, hits, dashes, or ultimates. **Never use solid opaque neon cylinders or spheres** as blasts; layer translucent emitters, beams, trails, and one light.

## 5-Beat Lifecycle
| Beat | % Life | Goal | Action |
|---|---|---|---|
| 1. Telegraph | 10-20% | Warn / read | Ground ring fade-in + cue |
| 2. Anticipation | 10-15% | Coil energy | Implosion / shrink ring |
| 3. Peak | 5-10% | Impact pop | White-hot flash, `Brightness 3-4`, FOV kick |
| 4. Sustain | 20-35% | Active hero | Continuous `Rate` or spinning arc |
| 5. Dissipation | 30-45% | Cool & fade | `Drag 3-8`, cool hue, `Transparency -> 1` |

## Layer Budget & Contrast Hierarchy
Frame **1 bright core** inside **darker secondary volume** so silhouettes read at 60+ studs:
- **Core** (`ZOffset 2..3`): hot seed/flash, 30-50% of hero size.
- **Body** (`ZOffset 0..1`): 1-2 layers defining shape (arc, vortex, plume).
- **Secondary** (`ZOffset 1..2`): 1-2 layers of sparks/wisps for direction.
- **Ground** (`ZOffset -1..0`): flat ring/scorch anchoring to floor.
- **Audio + Light**: max 1 `PointLight` (`Range <= 28`, `Shadows = false`) at peak.

**Temp**: Hot→cool (explosive); cool→hot (void). **`.dds` only**: `forcefield_{vortex,glow}`, `explosion01_{shockwave,core}`, `fire`, `fire_sparks`, `smoke`, `sparkles` (`_main.dds`). Use `SpreadAngle`.

## Primitive Matrix
| Need | Primitive | Setup |
|---|---|---|
| Glow, smoke, halo | `ParticleEmitter` | `FacingCamera` |
| Flat floor ring | `ParticleEmitter` | `VelocityPerpendicular`, emit `Top`, `Speed 0.05` |
| Sparks, streaks | `ParticleEmitter` | `VelocityParallel`, `Squash < 0` |
| Tether / laser | `Beam` | 2 `Attachment`s, `FaceCamera = true` |
| Blade / dash arc | `Trail` | 2 `Attachment`s, `WidthScale` taper |

## Generic Composer (`HelperKit`)
```lua
local HK = require(game:GetService("ReplicatedStorage"):WaitForChild("HelperKit"))

local function composeVFX(cf: CFrame, layers: { { [string]: any } }, totalLife: number): BasePart
    local root = HK.part({ Name = "VFXRoot", CFrame = cf, Size = Vector3.one * 0.2, Transparency = 1 })
    root.Parent = workspace
    local att = Instance.new("Attachment")
    att.Parent = root
    for _, s in ipairs(layers) do
        local pe = HK.emitter(att, s.tex, s.color, s.size, s.life, s.emit or 0.9)
        pe.ZOffset = s.z or 0
        pe.LightInfluence = s.influence or 0
        pe.Brightness = s.brightness or 2
        pe.Orientation = s.orient or Enum.ParticleOrientation.FacingCamera
        pe.Transparency = s.trans or NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.15, 0.08),
            NumberSequenceKeypoint.new(1, 1),
        })
        pe.Speed = s.speed or NumberRange.new(0.05, 0.2)
        pe.SpreadAngle = s.spread or Vector2.new(15, 15)
        pe.Drag = s.drag or 2
        pe:Emit(s.burst or 1)
    end
    HK.cleanup(root, math.clamp(totalLife, 0.2, 20) + 0.5)
    return root
end
```
