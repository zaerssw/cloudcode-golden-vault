# Weapon & Prop Detailing (Anti-Floating / Tapered Geometry)

Eliminate blocky slabs, toothpick blades, and disconnected floating handles on **every** weapon, tool, relic, or hard-surface prop.

## Mandatory Structural Rules
1. **NEVER chain off `Cylinder` CFrame**: Track numeric cursor `(x, y, z)` relative to `origin`. `uprightCylinder` rotates local-X by `90°` — chaining `cyl.CFrame * CFrame.new(0, dy, 0)` throws children **sideways**!
2. **True Scale Floors**: Weapons **`7.0–10.0` studs tall** (`gripH >= 1.6`, `bladeW >= 0.45` broadsword / `>= 0.28` katana, `bladeH >= 4.5`) — never tiny 2-stud karambits!
3. **Anchor & Ground**: Default `Anchored = true` (or `HK.weldModel(m, grip)` for a `Tool`). Finish with **`HK.groundModel(m, floorY)`** (computes exact world-space `minY` across all parts; never raw `GetBoundingBox()` when `PrimaryPart == nil` + rotated cylinder, and never `SetPrimaryPartCFrame`).
4. **Diamond, Curved & Tapered Blades** (never bare rectangular planks!):
   - Slim core `Part` + thin recessed fuller + subtle `Neon` strip + **paired mirrored `WedgePart` bevels** forming a sharp point.
   - **Curved blades (katana/sabre)**: Compute each segment's Z-tilt from its chord **`-math.atan2(dx, dy)`** (NOT a guessed `2°*i`!) and rotate the `Kissaki` tip to the final chord angle with matching `Z` blade thickness (zero stair-stepping or hollow fork tips!).
   - Heavy villain cleavers: wide asymmetric `Basalt`/`Slate` slab + inverted `WedgePart` tip + dorsal notch spines + hot `Neon` bevel edge flush to the tip.
5. **Guards, Grips & Pommels**: Wide hub (`1.6–2.4×` bladeW) + **swept angled `WedgePart`/bar wings** or `uprightCylinder` tsuba. Wrap grips with raised collars (`0.08` tall, `+0.04` wider). Counterweight pommel (`Ball` + radial rays or spike).
6. **CSG / `GeometryService`**: Native `WedgePart`/`CornerWedgePart` is fast and single-draw. Use `GeometryService:SubtractAsync`/`SweepPartAsync` (not `BasePart:UnionAsync`) only in `pcall`; meshes `< 20,000` tris.

## Valid `HelperKit` Methods (DO NOT invent others!)
`HK.part(props)` · `HK.wedge(props)` · `HK.cornerWedge(props)` · `HK.uprightCylinder(p, pos, r, h, c, m, t)` · `HK.groundModel(m, y)` (`alignModelToFloor` alias) · `HK.weldModel(m, root)` · `HK.emitter(...)` · `HK.trail(...)` · `HK.beam(...)` · `HK.spatialSound(...)` · `HK.tween(...)` · `HK.cleanup(...)`.

## Minimal Tapered Tip & Grounding Helper
```lua
--!strict
local HK = require(game:GetService("ReplicatedStorage"):WaitForChild("HelperKit"))
local function addDiamondTip(m: Model, baseCF: CFrame, w: number, t: number, h: number, floorY: number, col: Color3, mat: Enum.Material)
    -- Rotate Y (±pi/2), NEVER Z (Z makes a flat floating bar!)
    for _, s in { -1, 1 } do
        HK.wedge({ Parent = m, Name = "Tip_" .. s, Size = Vector3.new(t, h, w * 0.5),
            CFrame = baseCF * CFrame.new(s * w * 0.25, h * 0.5, 0) * CFrame.Angles(0, -s * math.pi * 0.5, 0),
            Color = col, Material = mat, CastShadow = true })
    end
    HK.groundModel(m, floorY) -- world-space minY + PivotTo
end
```
