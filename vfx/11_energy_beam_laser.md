# Energy Beam / Laser

## When to Use
Railguns, lasers, charged beam ultimates. Stack a white-hot **core `Beam`** inside a scrolling **outer sheath `Beam`**, capped with muzzle flare and target sparks.

## Parameters
| Layer | Texture | W / Size | Transp. | ColorSequence | Life | Speed | Rate | Z | Orient |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Core | `""` | `1, 1` | `.05` | `255,255,255` | `dur` | `TexSpd=0` | — | `1.5` | `FaceCam` |
| Sheath | `forcefield_glow_main.dds` | `3.2, 3.2` | `.3` | `color->165,95,255` | `dur` | `TexSpd=3.5` | — | `0` | `FaceCam` |
| Flare | `explosion01_core_main.dds` | `2.5->5.5` | `.1->1` | `white->color` | `.14` | `.01` | `18` | `2` | `Camera` |
| Sparks | `fire_sparks_main.dds` | `.4->0` | `0->1` | `white->color` | `.2..4` | `18..36` | `30` | `2.5` | `VelPar` |

## Luau Recipe
```lua
local HK = require(game:GetService("ReplicatedStorage"):WaitForChild("HelperKit"))
local T, rgb, ns, nr = "rbxasset://textures/particles/", Color3.fromRGB, NumberSequence.new, NumberRange.new

local function fireEnergyBeam(origin: Vector3, target: Vector3, color: Color3, duration: number)
    local root = HK.part({ Parent = workspace, Name = "EnergyBeamFX", Size = Vector3.new(0.2, 0.2, 0.2), Position = origin, Transparency = 1 })
    local a0 = Instance.new("Attachment")
    a0.WorldPosition = origin; a0.Parent = root
    local a1 = Instance.new("Attachment")
    a1.WorldPosition = target; a1.Parent = root

    local function beam(tex: string, w: number, col: ColorSequence, tr: number, z: number, spd: number): Beam
        local b = Instance.new("Beam")
        b.Attachment0 = a0; b.Attachment1 = a1; b.Texture = tex; b.TextureLength = 6; b.TextureSpeed = spd
        b.Width0 = 0; b.Width1 = 0; b.Color = col; b.Transparency = ns(tr)
        b.LightEmission = 1; b.FaceCamera = true; b.ZOffset = z; b.Parent = root
        HK.tween(b, 0.06, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Width0 = w, Width1 = w })
        return b
    end

    local core = beam("", 1, ColorSequence.new(Color3.new(1, 1, 1)), 0.05, 1.5, 0)
    local sheath = beam(T .. "forcefield_glow_main.dds", 3.2, ColorSequence.new(color, rgb(165, 95, 255)), 0.3, 0, 3.5)

    local flare = HK.emitter(a0, T .. "explosion01_core_main.dds", { Color3.new(1, 1, 1), color }, ns(2.5, 5.5), 0.14, 1)
    flare.Speed = nr(0.01, 0.01); flare.Rate = 18; flare.ZOffset = 2; flare.Enabled = true

    local sp = HK.emitter(a1, T .. "fire_sparks_main.dds", { Color3.new(1, 1, 1), color }, ns(0.4, 0), nr(0.2, 0.4), 1)
    sp.Orientation = Enum.ParticleOrientation.VelocityParallel; sp.Speed = nr(18, 36)
    sp.SpreadAngle = Vector2.new(80, 80); sp.Rate = 30; sp.ZOffset = 2.5; sp.Enabled = true

    task.delay(duration, function()
        flare.Enabled = false; sp.Enabled = false
        HK.tween(core, 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Width0 = 0, Width1 = 0 })
        HK.tween(sheath, 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Width0 = 0, Width1 = 0 })
    end)
    HK.cleanup(root, duration + 0.65)
end
```
