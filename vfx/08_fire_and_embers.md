# Fire & Embers (3-Layer Flame)

## When to Use
Torches, campfires, burning props, dragon breath tails. **3-layer stack**: white-yellow core, orange mid body, dark smoke + upward embers + 1 soft flicker `PointLight`.

## Parameters
| Layer | Texture | Size | Transp. | ColorSequence | Life | Speed | Rate | Z | Orient |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Core | `fire_main.dds` | `1.1->0` | `.05->1` | `255,255,220->255,200,65` | `.28..42` | `2.5..4.5` | `16` | `1` | `FacingCamera` |
| Mid | `fire_main.dds` | `1.8->2.4->.3` | `.2->1` | `255,150,35->195,40,15` | `.45..75` | `3..5.5` | `20` | `0` | `FacingCamera` |
| Smoke | `smoke_main.dds` | `1.5->4.6` | `.75->.45->1` | `48,42,40->25,25,28` | `1.2..2` | `2.5..4.5` | `8` | `-.5` | `FacingCamera` |
| Embers | `fire_sparks_main.dds` | `.22->0` | `0->1` | `255,240,160->255,95,20` | `.8..1.6` | `4..8` | `10` | `2` | `FacingCamera` |

## Luau Recipe
```lua
local HK = require(game:GetService("ReplicatedStorage"):WaitForChild("HelperKit"))
local T, rgb, ns, nr, kp = "rbxasset://textures/particles/", Color3.fromRGB, NumberSequence.new, NumberRange.new, NumberSequenceKeypoint.new

local function attachFire(parent: Instance, scale: number?): Folder
    local s = scale or 1
    local fx = Instance.new("Folder")
    fx.Name = "FireFX"; fx.Parent = parent

    local core = HK.emitter(parent, T .. "fire_main.dds", { rgb(255, 255, 220), rgb(255, 200, 65) }, ns(1.1 * s, 0), nr(0.28, 0.42), 1)
    core.Brightness = 3; core.ZOffset = 1; core.Speed = nr(2.5 * s, 4.5 * s); core.SpreadAngle = Vector2.new(12, 12); core.Rate = 16; core.Enabled = true

    local mid = HK.emitter(parent, T .. "fire_main.dds", { rgb(255, 150, 35), rgb(195, 40, 15) }, ns({ kp(0, 1.8 * s), kp(0.5, 2.4 * s), kp(1, 0.3 * s) }), nr(0.45, 0.75), 0.85)
    mid.Speed = nr(3 * s, 5.5 * s); mid.SpreadAngle = Vector2.new(22, 22); mid.Transparency = ns(0.2, 1); mid.Rate = 20; mid.Enabled = true

    local smoke = HK.emitter(parent, T .. "smoke_main.dds", { rgb(48, 42, 40), rgb(25, 25, 28) }, ns(1.5 * s, 4.6 * s), nr(1.2, 2), 0)
    smoke.LightInfluence = 0.8; smoke.ZOffset = -0.5; smoke.Speed = nr(2.5 * s, 4.5 * s); smoke.Acceleration = Vector3.new(0.8, 2.5, 0)
    smoke.Transparency = ns({ kp(0, 0.75), kp(0.3, 0.45), kp(1, 1) }); smoke.Rate = 8; smoke.Enabled = true

    local emb = HK.emitter(parent, T .. "fire_sparks_main.dds", { rgb(255, 240, 160), rgb(255, 95, 20) }, ns(0.22 * s, 0), nr(0.8, 1.6), 1)
    emb.ZOffset = 2; emb.Speed = nr(4 * s, 8 * s); emb.SpreadAngle = Vector2.new(32, 32); emb.Acceleration = Vector3.new(0, 2, 0); emb.Rate = 10; emb.Enabled = true

    local lt = Instance.new("PointLight")
    lt.Color = rgb(255, 165, 70); lt.Brightness = 2.4; lt.Range = 18 * s; lt.Shadows = false; lt.Parent = parent
    return fx
end
```
