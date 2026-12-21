# Universal Mesh, Welds, PBR & Grounding

Turn sculpted assemblies into production-ready models with clean collisions, reliable welding, PBR, and exact grounding for any tilt.

## 1. Primitive & MeshPart Matrix
| Class | Best Use | Notes |
|---|---|---|
| `Part` (`Block`/`Cylinder`/`Ball`) | Cores, trim, wheels, joints | Lowest cost; `Cylinder` stretches along local X |
| `WedgePart`/`CornerWedgePart` | Slopes, roofs, prows, wings | Native collision & shading |
| `MeshPart` | Organic/hero shapes | `SurfaceAppearance` PBR + `CollisionFidelity` |

`CollisionFidelity`: `Box` (small props), `Hull` (rocks/vehicles), `Default` (simple), `PreciseConvexDecomposition` (walk-inside arches/caves only).

## 2. `SurfaceAppearance` PBR Channels
Child of `MeshPart` (leave map IDs `""` until verified in Studio—never guess IDs):
- **ColorMap**: Neutral albedo (no baked shadows/AO).
- **NormalMap**: Tangent-space (`+Y` up) micro-bevels.
- **RoughnessMap**: `0` mirror, `0.35–0.6` painted/wood, `0.75–1.0` stone/matte.
- **MetalnessMap**: `0` dielectric or `1` bare metal. `AlphaMode = Enum.AlphaMode.Overlay`.
For `BasePart` textures, parent a `Decal`/`Texture` child.

## 3. `WeldConstraint` Rigging
- Set `model.PrimaryPart = root` (`Handle`, `Chassis`, `Hinge`).
- **Static**: `Anchored = true` on root (or all parts).
- **Movable** (tools, vehicles, doors): **`Anchored = false` on EVERY part**—one anchored trim freezes the whole assembly!
- Trim/detail: `Massless = true`, `CanCollide = false`.
- **Doors/turrets**: Weld leaf to `Hinge`, attach `Hinge` to frame via `HingeConstraint`/`Motor6D`.

## 4. Flag Hygiene (`HelperKit.part` defaults `CanCollide/Query/Touch/CastShadow=false`)
| Layer | Anchored | Collide | Query | Touch | Shadow |
|---|---|---|---|---|---|
| Static core/wall | `true` | `true` | `true` | `false` | `true` |
| Static trim/glass | `true` | `false` | `false` | `false` | `false` |
| Movable core | `false` | `true` | `true` | `true` | `true` |
| Movable trim (`Massless=true`) | `false` | `false` | `false` | `false` | `false` |

## 5. Weld & Rotated-Bounds Grounding Helpers
```lua
--!strict
local HelperKit = require(game:GetService("ReplicatedStorage"):WaitForChild("HelperKit"))

local function weldModel(model: Model, primary: BasePart, movable: boolean)
	model.PrimaryPart = primary
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = not movable
			if d ~= primary then
				d.Massless = movable and not d.CanCollide
				local wc = Instance.new("WeldConstraint")
				wc.Part0, wc.Part1, wc.Parent = primary, d, primary
			end
		end
	end
end

-- Exact grounding for ANY rotated/tilted Model onto groundY
local function groundModel(model: Model, groundY: number)
	local cf, sz = model:GetBoundingBox()
	local halfY = (math.abs(cf.RightVector.Y) * sz.X + math.abs(cf.UpVector.Y) * sz.Y + math.abs(cf.LookVector.Y) * sz.Z) * 0.5
	model:PivotTo(model:GetPivot() + Vector3.new(0, groundY - (cf.Position.Y - halfY), 0))
end

-- Example root anchor using HelperKit
local root = HelperKit.part({ Name = "Root", Size = Vector3.new(2, 1, 2), CanCollide = true, CanQuery = true, CastShadow = true })
```
