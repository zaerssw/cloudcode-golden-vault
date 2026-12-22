# Aura & Power-Up

## When to Use
Buffs, boss phases, charged ultimates. No solid opaque neon cylinders: layer rising wisps, flat foot ring, orbiting sparks, rim `Highlight`, and soft pulsing `PointLight`.

## Parameters
| Layer | Texture | Size | Transp. | ColorSequence | Life | Speed | Rate | Z | Orient |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Wisps | `forcefield_glow_main.dds` | `1.2->2.8->.4` | `1->.55->1` | `white->color` | `.7..1.2` | `3..6` | `18` | `.3` | `FacingCamera` |
| Base Ring | `explosion01_shockwave_main.dds` | `3.5->8.5` | `.45->1` | `color` | `.9` | `.01` | `2.5` | `-.8` | `VelPerp` |
| Sparks | `sparkles_main.dds` | `.45->0` | `.1->1` | `white->color` | `.55` | `1..3` | `14` | `1.5` | `FacingCamera` |
| Rim HL | — | — | `F=.88 O=.15` | `color` | loop | — | — | — | `Highlight` |
| Light | — | `Range=16` | — | `color` | loop | `B=1..2.2` | — | — | `NoShadow` |

## Luau Recipe
```lua
local HK = require(game:GetService("ReplicatedStorage"):WaitForChild("HelperKit"))
local RunService = game:GetService("RunService")
local T, ns, nr, kp = "rbxasset://textures/particles/", NumberSequence.new, NumberRange.new, NumberSequenceKeypoint.new

local function enableAura(char: Model, color: Color3, duration: number)
    local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
    if not hrp then return end

    local hl = Instance.new("Highlight")
    hl.FillColor = color; hl.FillTransparency = 0.88; hl.OutlineColor = color; hl.OutlineTransparency = 0.15; hl.Parent = char
    local lt = Instance.new("PointLight")
    lt.Color = color; lt.Brightness = 1.6; lt.Range = 16; lt.Shadows = false; lt.Parent = hrp

    local wisp = HK.emitter(hrp, T .. "forcefield_glow_main.dds", { Color3.new(1, 1, 1), color }, ns({ kp(0, 1.2), kp(0.5, 2.8), kp(1, 0.4) }), nr(0.7, 1.2), 0.9)
    wisp.Transparency = ns({ kp(0, 1), kp(0.3, 0.55), kp(1, 1) })
    wisp.LockedToPart = true; wisp.Speed = nr(3, 6); wisp.Rate = 18; wisp.Enabled = true

    local feet = Instance.new("Attachment")
    feet.Position = Vector3.new(0, -2.8, 0); feet.Parent = hrp
    local ring = HK.emitter(feet, T .. "explosion01_shockwave_main.dds", color, ns(3.5, 8.5), 0.9, 0.9)
    ring.Orientation = Enum.ParticleOrientation.VelocityPerpendicular; ring.EmissionDirection = Enum.NormalId.Top
    ring.Speed = nr(0.01, 0.02); ring.Rate = 2.5; ring.Transparency = ns(0.45, 1); ring.Enabled = true

    local orb = Instance.new("Attachment")
    orb.Parent = hrp
    local sp = HK.emitter(orb, T .. "sparkles_main.dds", { Color3.new(1, 1, 1), color }, ns(0.45, 0), 0.55, 1)
    sp.Speed = nr(1, 3); sp.Rate = 14; sp.Enabled = true

    local t = 0
    local conn = RunService.Heartbeat:Connect(function(dt)
        t += dt
        orb.Position = Vector3.new(math.cos(t * 5) * 2.8, math.sin(t * 3) * 1.4, math.sin(t * 5) * 2.8)
        lt.Brightness = 1.6 + math.sin(t * 4) * 0.6
    end)
    task.delay(duration, function()
        conn:Disconnect()
        wisp.Enabled = false; ring.Enabled = false; sp.Enabled = false
        HK.cleanup(hl, 0.2); HK.cleanup(lt, 0.2); HK.cleanup(feet, 1.2); HK.cleanup(orb, 1.2); HK.cleanup(wisp, 1.2)
    end)
end
```
