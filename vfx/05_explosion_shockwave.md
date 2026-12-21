# Explosion & Shockwave (3-Stage)

## When to Use
Bombs, slams, meteors: **Anticipation** (0–.08s pinch) -> **Peak** (.08–.32s flash/ring/`trauma=.75`) -> **Dissipation** (.32–2.2s smoke/sparks).

## Parameters
|Layer|Texture|Size|Tr.|Color|Life|Spd|N|Z|Orient|
|---|---|---|---|---|---|---|---|---|---|
|Pinch|`explosion01_implosion_main.dds`|`10->1`|`.4->0`|`255,185,90`|`.1`|`.01`|1|2|`Cam`|
|Core|`explosion01_core_main.dds`|`3->16`|`0->1`|`w->255,165,50`|`.22`|`.01`|2|3|`Cam`|
|Fire|`fire_main.dds`|`5->12`|`.1->1`|`255,225,120->255,85,20`|`.45..85`|`8..18`|18|1.5|`Cam`|
|Ring|`explosion01_shockwave_main.dds`|`4->42`|`.15->1`|`255,220,160`|`.45`|`.01`|2|-.5|`VelPerp`|
|Smoke|`smoke_main.dds`|`6->16`|`.3->1`|`65,55,50->28,28,32`|`1.2..2.2`|`5..14`|22|0|`Cam`|
|Spark|`fire_sparks_main.dds`|`.5->0`|`0->1`|`255,240,180->255,90,20`|`.4..9`|`24..52`|20|2.5|`VelPar`|

## Luau Recipe
```lua
local HK = require(game:GetService("ReplicatedStorage"):WaitForChild("HelperKit"))
local T, rgb, ns, nr = "rbxasset://textures/particles/", Color3.fromRGB, NumberSequence.new, NumberRange.new
local function spawnExplosion(pos: Vector3, k: number?)
    local s, PO, V2 = k or 1, Enum.ParticleOrientation, Vector2.new
    local root = HK.part({ Parent = workspace, Name = "BlastFX", Size = Vector3.one * 0.2, Position = pos, Transparency = 1 })
    local lt = Instance.new("PointLight")
    lt.Color = rgb(255, 175, 80); lt.Brightness = 8; lt.Range = 28 * s; lt.Shadows = false; lt.Parent = root
    local function em(n: string, c: any, a: number, b: number, l: any, le: number, s0: number?, s1: number?, ang: number?)
        local e = HK.emitter(root, T .. n .. "_main.dds", c, ns(a * s, b * s), l, le)
        if s0 then e.Speed = nr(s0 * s, (s1 or s0) * s) end
        if ang then e.SpreadAngle = V2(ang, ang) end
        return e
    end
    em("explosion01_implosion", rgb(255, 185, 90), 10, 1, 0.1, 1):Emit(1)
    task.delay(0.08, function()
        if not root.Parent then return end
        local c = em("explosion01_core", { Color3.new(1, 1, 1), rgb(255, 165, 50) }, 3, 16, 0.22, 1)
        c.Brightness = 4; c.ZOffset = 3; c:Emit(2)
        local f = em("fire", { rgb(255, 225, 120), rgb(255, 85, 20) }, 5, 12, nr(0.45, 0.85), 0.85, 8, 18, 180)
        f.Drag = 4; f:Emit(18)
        local r = em("explosion01_shockwave", rgb(255, 220, 160), 4, 42, 0.45, 0.9, 0.01, 0.02)
        r.Orientation = PO.VelocityPerpendicular; r.EmissionDirection = Enum.NormalId.Top; r:Emit(2)
        local m = em("smoke", { rgb(65, 55, 50), rgb(28, 28, 32) }, 6, 16, nr(1.2, 2.2), 0, 5, 14, 120)
        m.LightInfluence = 0.8; m.Acceleration = Vector3.yAxis * 6; m.Transparency = ns(0.3, 1); m:Emit(22)
        local p = em("fire_sparks", { rgb(255, 240, 180), rgb(255, 90, 20) }, 0.5, 0, nr(0.4, 0.9), 1, 24, 52, 180)
        p.Orientation = PO.VelocityParallel; p:Emit(20)
        HK.tween(lt, 0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Brightness = 0, Range = 6 })
        HK.spatialSound(root, "rbxasset://sounds/impact_explosion_03.mp3", 0.9, math.random(92, 108) / 100, false, 220):Play()
    end)
    HK.cleanup(root, 2.8)
end
```
