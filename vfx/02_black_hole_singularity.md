# Black Hole Singularity

## When to Use
Gravity wells, void bosses, portal collapses. ZERO solid neon cylinders: matte black sphere + white-gold `Highlight` rim + flat `VelocityPerpendicular` swirl + soft glow/smoke + ground ripple + spatial rumble.

## Parameters
| Layer | Texture | Size | Transp. | ColorSequence | Life | Speed | Rate | Z | Orient |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Core | — | `8,8,8` | `0` | `4,4,8` | — | — | — | — | `Ball` |
| Rim HL | — | — | `F=1 O=.08` | `255,220,145` | — | — | — | — | `Highlight` |
| Swirl | `forcefield_vortex_main.dds` | `18->24` | `1->.2->1` | `255,200,100->110,35,130` | `2..2.8` | `.01` | `6` | `.5` | `VelPerp` |
| Halo | `forcefield_glow_main.dds` | `14->16` | `.45->1` | `255,230,170->255,140,40` | `1.2..1.5` | `.01` | `3` | `-1` | `FacingCamera` |
| Smoke | `smoke_main.dds` | `4->10` | `.6->1` | `40,20,30->15,8,18` | `1.4..2` | `1.5..3` | `12` | `.2` | `FacingCamera` |
| Ring | `explosion01_shockwave_main.dds` | `6->34` | `.3->1` | `255,190,100->140,60,180` | `1..1.4` | `.01` | `1.5` | `-.5` | `VelPerp` |

## Luau Recipe
```lua
local HK = require(game:GetService("ReplicatedStorage"):WaitForChild("HelperKit"))
local T, rgb, ns, nr = "rbxasset://textures/particles/", Color3.fromRGB, NumberSequence.new, NumberRange.new

local function spawnBlackHole(origin: Vector3, life: number): Part
    local core = HK.part({
        Parent = workspace, Name = "Singularity", Shape = Enum.PartType.Ball,
        Size = Vector3.new(8, 8, 8), Position = origin, Color = rgb(4, 4, 8), Material = Enum.Material.SmoothPlastic,
    })
    local hl = Instance.new("Highlight")
    hl.FillTransparency = 1; hl.OutlineColor = rgb(255, 220, 145); hl.OutlineTransparency = 0.08; hl.Parent = core

    local swirl = HK.emitter(core, T .. "forcefield_vortex_main.dds", { rgb(255, 200, 100), rgb(110, 35, 130) }, ns(18, 24), nr(2, 2.8), 0.9)
    swirl.Orientation = Enum.ParticleOrientation.VelocityPerpendicular; swirl.EmissionDirection = Enum.NormalId.Top
    swirl.Speed = nr(0.01, 0.02); swirl.RotSpeed = nr(65, 95); swirl.Rate = 6; swirl.ZOffset = 0.5; swirl.Enabled = true

    local glow = HK.emitter(core, T .. "forcefield_glow_main.dds", rgb(255, 190, 95), ns(14, 16), nr(1.2, 1.5), 1)
    glow.Speed = nr(0.01, 0.01); glow.Rate = 3; glow.ZOffset = -1; glow.Enabled = true

    local smoke = HK.emitter(core, T .. "smoke_main.dds", { rgb(40, 20, 30), rgb(15, 8, 18) }, ns(4, 10), nr(1.4, 2), 0)
    smoke.Speed = nr(1.5, 3); smoke.Rate = 12; smoke.Transparency = ns(0.6, 1); smoke.Enabled = true

    local ring = HK.emitter(core, T .. "explosion01_shockwave_main.dds", { rgb(255, 190, 100), rgb(140, 60, 180) }, ns(6, 34), nr(1, 1.4), 0.8)
    ring.Orientation = Enum.ParticleOrientation.VelocityPerpendicular; ring.EmissionDirection = Enum.NormalId.Top
    ring.Speed = nr(0.01, 0.02); ring.Rate = 1.5; ring.ZOffset = -0.5; ring.Enabled = true

    HK.spatialSound(core, "rbxasset://sounds/action_falling.ogg", 0.5, 0.35, true, 160):Play() -- verified only!
    HK.cleanup(core, life)
    return core
end
```
