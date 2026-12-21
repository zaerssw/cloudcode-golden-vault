# Lightning Strike

## When to Use
Thunder smites, electric ults, chain bolts: multi-segment `Beam` + vertical pillar + ground ring/scorch + sparks + `PointLight` pulse.

## Beam Notes
Bezier arcs: set `CurveSize0`/`CurveSize1`, **`Segments >= 10`**, `TextureMode` (`Stretch`/`Wrap`/`Static`). Use Perlin `math.noise` jitter & pool bolts (`SamyBlue/Lightning-Beams` has older patterns).

## Parameters
|Layer|Texture|W/Size|Tr.|Color|Life|Spd|N|Z|Orient|
|---|---|---|---|---|---|---|---|---|---|
|Bolt|`""`|`1.3,.9`|`0->1`|`w->130,210,255`|`.16s`|—|7|2|`FaceCam`|
|Pillar|`forcefield_glow_main.dds`|`6,3`|`.35->1`|`165,225,255->80,145,255`|`.24s`|—|1|0|`FaceCam`|
|Ring|`explosion01_shockwave_main.dds`|`2->24`|`.1->1`|`180,235,255`|`.32`|`.01`|1|`-.4`|`VelPerp`|
|Spark|`fire_sparks_main.dds`|`.4->0`|`0->1`|`w->115,200,255`|`.25..5`|`20..45`|20|2.5|`VelPar`|
|Scorch|`smoke_main.dds`|`2->6`|`.45->1`|`35,38,48->18,20,26`|`.8..1.2`|`2..6`|8|`-.6`|`Cam`|

## Luau Recipe
```lua
local HK = require(game:GetService("ReplicatedStorage"):WaitForChild("HelperKit"))
local T, rgb, ns, nr = "rbxasset://textures/particles/", Color3.fromRGB, NumberSequence.new, NumberRange.new
local Q, O, PO, W = Enum.EasingStyle.Quad, Enum.EasingDirection.Out, Enum.ParticleOrientation, Color3.new(1, 1, 1)

local function spawnLightning(pos: Vector3, h: number?, sd: number?)
    local ht, segs, seed, atts = h or 70, 7, sd or os.clock(), {}
    local root = HK.part({ Parent = workspace, Name = "BoltFX", Size = Vector3.one * 0.2, Position = pos, Transparency = 1 })
    for i = 0, segs do
        local a, j = Instance.new("Attachment"), (i == 0 or i == segs) and 0 or 5
        a.Position = Vector3.new(math.noise(i * 0.9, seed) * j, ht * (1 - i / segs), math.noise(seed, i * 0.9) * j)
        a.Parent = root; atts[i + 1] = a
    end
    local function mk(a0, a1, w0, w1, tx, c0, c1, d, z)
        local b = Instance.new("Beam")
        b.Attachment0 = a0; b.Attachment1 = a1; b.Width0 = w0; b.Width1 = w1; b.Segments = 10
        b.Texture = tx; b.TextureMode = Enum.TextureMode.Stretch; b.ZOffset = z
        b.LightEmission = 1; b.FaceCamera = true; b.Color = ColorSequence.new(c0, c1); b.Parent = root
        HK.tween(b, d, Q, O, { Width0 = 0, Width1 = 0 })
    end
    for i = 1, segs do mk(atts[i], atts[i + 1], 1.3, 0.9, "", W, rgb(130, 210, 255), 0.16, 2) end
    mk(atts[1], atts[segs + 1], 6, 3, T .. "forcefield_glow_main.dds", rgb(165, 225, 255), rgb(80, 145, 255), 0.24, 0)
    local r = HK.emitter(root, T .. "explosion01_shockwave_main.dds", rgb(180, 235, 255), ns(2, 24), 0.32, 1)
    r.Orientation = PO.VelocityPerpendicular; r.EmissionDirection = Enum.NormalId.Top; r.Speed = nr(0.01, 0.02); r:Emit(1)
    local sp = HK.emitter(atts[segs + 1], T .. "fire_sparks_main.dds", { W, rgb(115, 200, 255) }, ns(0.4, 0), nr(0.25, 0.5), 1)
    sp.Orientation = PO.VelocityParallel; sp.Speed = nr(20, 45); sp.Drag = 4; sp.SpreadAngle = Vector2.new(80, 80); sp:Emit(20)
    local lt = Instance.new("PointLight")
    lt.Color = rgb(160, 220, 255); lt.Brightness = 10; lt.Range = 28; lt.Shadows = false; lt.Parent = root
    HK.tween(lt, 0.18, Q, O, { Brightness = 0 }); HK.cleanup(root, 1.4)
end
```
