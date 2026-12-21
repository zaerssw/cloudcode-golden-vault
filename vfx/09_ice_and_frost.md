# Ice & Frost Burst

## When to Use
Cryo spells, freeze procs, glacier slams. Pair `Ice` `WedgePart` shards with cold ground mist, frost ring, brittle sparkles, and cyan `Highlight`.

## Parameters
| Layer | Texture | Size | Transp. | Color | Life | Speed | N | Z | Orient |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Ring | `explosion01_shockwave_main.dds` | `2->20` | `.2->1` | `235,252,255->95,195,255` | `.36` | `.01` | 1 | -.3 | `VelPerp` |
| Mist | `smoke_main.dds` | `3->8.5` | `.45->1` | `225,245,255->130,200,240` | `1.1..1.8` | `4..9` | 14 | 0 | `Cam` |
| Glint | `sparkles_main.dds` | `.45->0` | `0->1` | `white->135,230,255` | `.7..1.4` | `6..18` | 22 | 2 | `Cam` |
| Shard | — | `.55,3,.85` | `.18` | `165,230,255` | `.9s` | static | 6 | — | `Ice` |

## Luau Recipe
```lua
local HK = require(game:GetService("ReplicatedStorage"):WaitForChild("HelperKit"))
local T, rgb, ns, nr, V3 = "rbxasset://textures/particles/", Color3.fromRGB, NumberSequence.new, NumberRange.new, Vector3.new
local ES, ED = Enum.EasingStyle, Enum.EasingDirection

local function spawnFrostBurst(pos: Vector3, target: Model?)
    local root = HK.part({ Parent = workspace, Name = "FrostFX", Size = V3(0.2, 0.2, 0.2), Position = pos, Transparency = 1 })
    local r = HK.emitter(root, T .. "explosion01_shockwave_main.dds", { rgb(235, 252, 255), rgb(95, 195, 255) }, ns(2, 20), 0.36, 0.85)
    r.Orientation = Enum.ParticleOrientation.VelocityPerpendicular; r.EmissionDirection = Enum.NormalId.Top; r.Speed = nr(0.01, 0.02); r:Emit(1)
    local m = HK.emitter(root, T .. "smoke_main.dds", { rgb(225, 245, 255), rgb(130, 200, 240) }, ns(3, 8.5), nr(1.1, 1.8), 0.25)
    m.LightInfluence = 0.5; m.Speed = nr(4, 9); m.Drag = 4; m.Acceleration = V3(0, -1, 0); m.SpreadAngle = Vector2.new(90, 18); m.Transparency = ns(0.45, 1); m:Emit(14)
    local g = HK.emitter(root, T .. "sparkles_main.dds", { Color3.new(1, 1, 1), rgb(135, 230, 255) }, ns(0.45, 0), nr(0.7, 1.4), 1)
    g.ZOffset = 2; g.Speed = nr(6, 18); g.Acceleration = V3(0, -10, 0); g.SpreadAngle = Vector2.new(75, 75); g:Emit(22)
    for i = 1, 6 do
        local a = (i / 6) * math.pi * 2
        local sh = Instance.new("WedgePart")
        sh.Anchored = true; sh.CanCollide = false; sh.CanQuery = false; sh.CanTouch = false; sh.CastShadow = false
        sh.Material = Enum.Material.Ice; sh.Color = rgb(165, 230, 255); sh.Transparency = 0.18; sh.Size = V3(0.55, 0.2, 0.85)
        sh.CFrame = CFrame.new(pos + V3(math.cos(a) * 2.4, 0.1, math.sin(a) * 2.4)) * CFrame.Angles(-0.44, -a, 0); sh.Parent = root
        HK.tween(sh, 0.14, ES.Back, ED.Out, { Size = V3(0.55, 3, 0.85) })
        task.delay(0.55, function()
            if sh.Parent then HK.tween(sh, 0.35, ES.Quad, ED.In, { Size = V3(0.1, 0.1, 0.1), Transparency = 1 }) end
        end)
    end
    if target then
        local hl = Instance.new("Highlight")
        hl.FillColor = rgb(145, 225, 255); hl.FillTransparency = 0.45; hl.OutlineColor = rgb(225, 250, 255); hl.OutlineTransparency = 0.1; hl.Parent = target
        HK.tween(hl, 0.9, ES.Quad, ED.Out, { FillTransparency = 1, OutlineTransparency = 1 }); HK.cleanup(hl, 1)
    end
    HK.cleanup(root, 2)
end
```
