# Weapon & Prop Detailing (Anti-Floating / Tapered Geometry)

Eliminate blocky slabs, toothpick blades, and disconnected floating handles on **every** weapon, tool, relic, or hard-surface prop.

## Mandatory Structural Rules
1. **NEVER chain off `Cylinder` CFrame**: Track a plain numeric cursor `local y = 0` relative to `origin` (`origin * CFrame.new(x, y, z)`). `uprightCylinder` rotates local-X by `90°` — chaining `cyl.CFrame * CFrame.new(0, dy, 0)` throws children **sideways**!
2. **True Scale Floors**: Weapons **`7.0–10.0` studs tall** (`gripH >= 1.6`, `bladeW >= 0.45` broadsword / `>= 0.28` katana, `bladeH >= 4.5`) so silhouettes read clearly from 30 studs — never tiny 2-stud karambits!
3. **Anchor & Ground**: Default `Anchored = true` (or `HK.weldModel(m, grip)` before unanchoring a `Tool`), finish with **`HK.groundModel(m, floorY)`** (`GetBoundingBox`+`PivotTo`; never `SetPrimaryPartCFrame`).
3. **Diamond & Tapered Blades** (never bare rectangular planks!):
   - Combine a slim core steel `Part` + thin recessed fuller + subtle `Neon` rune strip + **paired mirrored `WedgePart` bevels** forming a tapered sharp point.
   - For curved blades (katana/sabre): step segment angles `2°–3°` smoothly with overlapping `0.06` stud joints so segments fuse seamlessly instead of looking like stairs.
   - For heavy villain cleavers: wide asymmetric `Basalt`/`Slate` slab + large inverted `WedgePart` tip + dorsal notch spines + hot `Neon` bevel edge.
4. **Guards, Grips & Pommels**:
   - Wide hub (`1.6–2.4×` blade width) + **swept angled `WedgePart`/bar extensions** (wings, curved horns, or circular `uprightCylinder` tsuba).
   - Wrap grips with spaced raised `Metal` collars/rings (`0.08` tall, `0.04` wider than grip).
   - Counterweight pommel (`Ball` + radial rays or inverted `WedgePart` spike).
5. **CSG / `GeometryService` note**: Native `WedgePart`/`CornerWedgePart` is fast and single-draw. Use `GeometryService:SubtractAsync` / `SweepPartAsync` (replaces legacy `BasePart:UnionAsync`) only in `pcall` for complex cutouts; meshes stay `< 20,000` tris.

## Valid `HelperKit` Methods (DO NOT invent others!)
`HK.part(props)` · `HK.wedge(props)` · `HK.cornerWedge(props)` · `HK.uprightCylinder(p, pos, r, h, c, m, t)` · `HK.groundModel(m, y)` (`alignModelToFloor` alias) · `HK.weldModel(m, root)` · `HK.emitter(...)` · `HK.trail(...)` · `HK.beam(...)` · `HK.spatialSound(...)` · `HK.tween(...)` · `HK.cleanup(...)`.

## Minimal Tapered Tip Helper
```lua
--!strict
local HK = require(game:GetService("ReplicatedStorage"):WaitForChild("HelperKit"))
local function addDiamondTip(m: Instance, baseCF: CFrame, bladeW: number, bladeT: number, tipH: number, col: Color3, mat: Enum.Material)
    for _, s in { -1, 1 } do
        HK.wedge({
            Parent = m, Name = "Tip_" .. s,
            Size = Vector3.new(bladeT, tipH, bladeW * 0.5),
            CFrame = baseCF * CFrame.new(s * bladeW * 0.25, tipH * 0.5, 0) * CFrame.Angles(0, -s * math.pi * 0.5, 0),
            Color = col, Material = mat, CastShadow = true,
        })
    end
end
```
