# Water Splash & Surface Ripple

## When to Use
Dives, waterfall bases, hydro spells, water impacts. Layer translucent light-cyan **foam mist**, gravity-arced **droplets**, staggered flat **surface ripples** (`Y + 0.08`), and spatial splash audio.

## Exact Parameters
| Layer | Texture | Size | Transparency | ColorSequence | Lifetime | Speed | Burst | ZOffset | Orientation |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Ripple (x2) | `explosion01_shockwave_main.dds` | `1.8->18` | `0.35->1` | `230,250,255 -> 115,210,240` | `0.65..0.9` | `0.01` | `1` x2 | `-0.2` | `VelocityPerpendicular` |
| Foam Mist | `smoke_main.dds` | `1.6->5.2` | `0.35->1` | `245,252,255 -> 165,225,245` | `0.45..0.8` | `8..16` | `14` | `0.5` | `FacingCamera` |
| Droplets | `forcefield_glow_main.dds` | `0.45->0.15` | `0.1->0.9` | `240,252,255 -> 125,215,245` | `0.55..0.95` | `16..28` | `22` | `1.5` | `VelocityParallel` |

## Luau Recipe
```lua
local HK = require(game:GetService("ReplicatedStorage"):WaitForChild("HelperKit"))
local TEX = "rbxasset://textures/particles/"

local function spawnWaterSplash(surfacePos: Vector3, scale: number?)
    local s = scale or 1
    local root = HK.part({
        Parent = workspace, Name = "WaterSplash", Size = Vector3.new(0.2, 0.2, 0.2),
        Position = surfacePos + Vector3.new(0, 0.08, 0), Transparency = 1,
    })
    local ripple = HK.emitter(root, TEX .. "explosion01_shockwave_main.dds",
        { Color3.fromRGB(230, 250, 255), Color3.fromRGB(115, 210, 240) },
        NumberSequence.new(1.8 * s, 18 * s), NumberRange.new(0.65, 0.9), 0.35)
    ripple.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
    ripple.EmissionDirection = Enum.NormalId.Top
    ripple.Speed = NumberRange.new(0.01, 0.02)
    ripple.Transparency = NumberSequence.new(0.35, 1)
    ripple:Emit(1)
    task.delay(0.18, function()
        if ripple.Parent then ripple:Emit(1) end
    end)

    local foam = HK.emitter(root, TEX .. "smoke_main.dds",
        { Color3.fromRGB(245, 252, 255), Color3.fromRGB(165, 225, 245) },
        NumberSequence.new(1.6 * s, 5.2 * s), NumberRange.new(0.45, 0.8), 0.2)
    foam.LightInfluence = 0.7; foam.Speed = NumberRange.new(8 * s, 16 * s); foam.Drag = 4
    foam.Acceleration = Vector3.new(0, -14, 0); foam.SpreadAngle = Vector2.new(42, 42)
    foam.Transparency = NumberSequence.new(0.35, 1); foam:Emit(14)

    local drops = HK.emitter(root, TEX .. "forcefield_glow_main.dds",
        { Color3.fromRGB(240, 252, 255), Color3.fromRGB(125, 215, 245) },
        NumberSequence.new(0.45 * s, 0.15 * s), NumberRange.new(0.55, 0.95), 0.45)
    drops.Orientation = Enum.ParticleOrientation.VelocityParallel
    drops.Speed = NumberRange.new(16 * s, 28 * s); drops.Acceleration = Vector3.new(0, -45, 0)
    drops.SpreadAngle = Vector2.new(35, 35); drops.ZOffset = 1.5; drops:Emit(22)

    HK.spatialSound(root, "rbxasset://sounds/impact_water.mp3", 0.75, math.random(92, 108) / 100, false, 150):Play()
    HK.cleanup(root, 1.5)
end
```
