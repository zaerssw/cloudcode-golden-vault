# Hit Impact Burst

## When to Use
Melee hits, projectiles, parries, slam contacts. Keep duration snappy (`0.18–0.38s`) so combat reads cleanly.

## Parameters
| Layer | Texture | Size | Transp. | ColorSequence | Life | Speed | Burst | Z | Orient |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Flash | `explosion01_core_main.dds` | `1.2->6.5` | `0->1` | `255,255,255->255,200,100` | `.10..14` | `.01` | `1` | `3` | `FacingCamera` |
| Sparks | `fire_sparks_main.dds` | `.45->0` | `0->1` | `255,250,210->255,130,35` | `.18..34` | `22..44` | `16` | `2` | `VelPar` |
| Dust | `smoke_main.dds` | `1.4->4.6` | `.35->1` | `195,185,170->110,105,100` | `.28..46` | `6..14` | `8` | `0` | `FacingCamera` |
| Ring | `explosion01_shockwave_main.dds` | `1->9` | `.15->1` | `255,245,215->255,170,80` | `.18..22` | `.01` | `1` | `1` | `VelPerp` |

## Luau Recipe
```lua
local HK = require(game:GetService("ReplicatedStorage"):WaitForChild("HelperKit"))
local T, rgb, ns, nr = "rbxasset://textures/particles/", Color3.fromRGB, NumberSequence.new, NumberRange.new

local function spawnHitImpact(pos: Vector3, normal: Vector3, target: Model?)
    local anchor = HK.part({
        Parent = workspace, Name = "HitImpact", Size = Vector3.new(0.2, 0.2, 0.2),
        CFrame = CFrame.lookAt(pos, pos + normal), Transparency = 1,
    })
    local flash = HK.emitter(anchor, T .. "explosion01_core_main.dds", { Color3.new(1, 1, 1), rgb(255, 200, 100) }, ns(1.2, 6.5), nr(0.10, 0.14), 1)
    flash.Brightness = 4; flash.ZOffset = 3; flash.Speed = nr(0.01, 0.01); flash:Emit(1)

    local ring = HK.emitter(anchor, T .. "explosion01_shockwave_main.dds", rgb(255, 225, 160), ns(1, 9), nr(0.18, 0.22), 0.9)
    ring.Orientation = Enum.ParticleOrientation.VelocityPerpendicular; ring.EmissionDirection = Enum.NormalId.Front
    ring.Speed = nr(0.01, 0.01); ring.ZOffset = 1; ring:Emit(1)

    local sp = HK.emitter(anchor, T .. "fire_sparks_main.dds", { rgb(255, 250, 210), rgb(255, 130, 35) }, ns(0.45, 0), nr(0.18, 0.34), 1)
    sp.Orientation = Enum.ParticleOrientation.VelocityParallel
    sp.Speed = nr(22, 44); sp.Drag = 6; sp.SpreadAngle = Vector2.new(85, 85); sp.ZOffset = 2; sp:Emit(16)

    local dust = HK.emitter(anchor, T .. "smoke_main.dds", { rgb(195, 185, 170), rgb(110, 105, 100) }, ns(1.4, 4.6), nr(0.28, 0.46), 0)
    dust.LightInfluence = 0.8; dust.Speed = nr(6, 14); dust.Drag = 5
    dust.SpreadAngle = Vector2.new(65, 65); dust.Transparency = ns(0.35, 1); dust:Emit(8)

    if target then
        local hl = Instance.new("Highlight")
        hl.FillColor = Color3.new(1, 1, 1); hl.FillTransparency = 0.2; hl.OutlineTransparency = 0.3; hl.Parent = target
        HK.tween(hl, 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { FillTransparency = 1, OutlineTransparency = 1 })
        HK.cleanup(hl, 0.15)
    end
    HK.cleanup(anchor, 0.7)
end
```
