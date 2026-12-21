# Sword Slash Arc

## When to Use
Melee swings, katana dashes, combo finishers. Pair a live blade `Trail` (`WidthScale` taper) with a curved `Beam` smear, tangent sparks, impact pop, and wind whoosh (`PlaybackSpeed 1.15–1.35`).

## Layers & Exact Parameters
| Layer | Texture | Size / Width | Transparency | ColorSequence | Lifetime | Speed | Burst | ZOffset | Orientation |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Blade Trail | `forcefield_glow_main.dds` | `WidthScale 1->0` | `0.1->1` | `255,255,255 -> 110,210,255` | `0.16` | — | — | — | `FaceCamera` |
| Arc Beam | `forcefield_glow_main.dds` | `W0=3.2, W1=0.5` | `0.05` | `255,255,255 -> 80,190,255` | `0.18s` | `TexSpd=4` | 1 | `1` | `FaceCamera` |
| Sparks | `fire_sparks_main.dds` | `0.35->0` | `0->1` | `255,245,200 -> 110,200,255` | `0.18..0.32` | `18..36` | `14` | `2` | `VelocityParallel` |
| Hit Pop | `explosion01_core_main.dds` | `1.5->5.5` | `0.05->1` | `255,255,255 -> 140,220,255` | `0.12..0.18` | `0.01` | `1` | `2.5` | `FacingCamera` |

## Luau Recipe
```lua
local HK = require(game:GetService("ReplicatedStorage"):WaitForChild("HelperKit"))
local TEX = "rbxasset://textures/particles/"

local function attachBladeTrail(blade: BasePart): Trail
    local a0 = Instance.new("Attachment")
    a0.Position = Vector3.new(0, -blade.Size.Y * 0.45, 0)
    a0.Parent = blade
    local a1 = Instance.new("Attachment")
    a1.Position = Vector3.new(0, blade.Size.Y * 0.5, 0)
    a1.Parent = blade
    local tr = HK.trail(blade, a0, a1,
        { Color3.new(1, 1, 1), Color3.fromRGB(110, 210, 255) },
        NumberSequence.new(1, 0), 0.16)
    tr.Texture = TEX .. "forcefield_glow_main.dds"
    tr.LightEmission = 1; tr.FaceCamera = true
    tr.Transparency = NumberSequence.new(0.1, 1); tr.Enabled = false
    return tr
end

local function spawnSlashArc(cf: CFrame, radius: number, color: Color3)
    local root = HK.part({ Parent = workspace, Name = "SlashArc", Size = Vector3.new(0.2, 0.2, 0.2), CFrame = cf, Transparency = 1 })
    local a0 = Instance.new("Attachment")
    a0.Position = Vector3.new(-radius, 0, 0); a0.Parent = root
    local a1 = Instance.new("Attachment")
    a1.Position = Vector3.new(radius, 0, 0); a1.Parent = root
    local b = Instance.new("Beam")
    b.Attachment0 = a0; b.Attachment1 = a1
    b.CurveSize0 = -radius * 0.9; b.CurveSize1 = radius * 0.9; b.Segments = 20
    b.Width0 = 3.2; b.Width1 = 0.5; b.LightEmission = 1; b.FaceCamera = true
    b.Texture = TEX .. "forcefield_glow_main.dds"
    b.Color = ColorSequence.new(Color3.new(1, 1, 1), color)
    b.Transparency = NumberSequence.new(0.05); b.Parent = root

    local sp = HK.emitter(a1, TEX .. "fire_sparks_main.dds", { Color3.new(1, 1, 1), color },
        NumberSequence.new(0.35, 0), NumberRange.new(0.18, 0.32), 1)
    sp.Orientation = Enum.ParticleOrientation.VelocityParallel
    sp.Speed = NumberRange.new(18, 36); sp.SpreadAngle = Vector2.new(45, 45); sp:Emit(14)

    HK.tween(b, 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Width0 = 0, Width1 = 0 })
    HK.cleanup(root, 0.5)
end
```
