# Universal Form Decomposition (Any 3D Object)

Sculpt ANY unseen 3D asset (weapon, furniture, machine, prop, statue, gadget, architecture) by decomposing volume before detail.

## 1. Bounding Box & 70 / 20 / 10 Mass Split
1. **Outer ratios (`W:D:H`)**: Scale vs R15 (~5.0 studs tall). Avoid `1:1:1` cubes; favor `1:1.6:2.6` or `3:2:1`.
2. **Primary (70%)**: 1–3 calm hero shapes defining the class (blade, chassis, torso, tabletop, column).
3. **Secondary (20%)**: Functional connectors (guards, legs, vents, brackets, overhangs, plinths).
4. **Tertiary (10%)**: Accents clustered at joints/edges (rivets, collars, trim ribs, buttons). Never scatter evenly.

## 2. Symmetry Planes & Negative Space
- **Bilateral (X)**: Build right half; mirror `X = -pos.X` and invert Y/Z tilt signs.
- **Radial (N-fold Y)**: Step angles `2π * i / N` (wheels, gears, lanterns, shrines).
- **Asymmetric (Y)**: Step tiers unequally (`0.18H, 0.56H, 0.26H`).
- **Negative space**: Keep clear cutouts (`≥ 0.35` studs) inside handles, guards, legs, arches, and struts so the silhouette reads at 40 studs.

## 3. Surface Transitions (Anti-Box Rules)
| Transition | Spec | Role |
|---|---|---|
| **Bevel/Chamfer** | `WedgePart`/`45°` bar (`0.06–0.2`) | Specular edge highlight |
| **Collar/Flange** | `+0.10–0.25` stud proud band | Bridges material swaps |
| **Trim Rib** | `0.10–0.20` wide, `+0.08` proud | Breaks long flat faces |
| **Recessed Seam** | Dark core inset `0.04–0.08` | Panel lines, armor gaps |

Offset overlapping coplanar faces by **≥ 0.02 studs** on every axis to stop Z-fighting.

## 4. Exact Face-to-Face Offset Math (Zero Gaps)
```lua
--!strict
local HelperKit = require(game:GetService("ReplicatedStorage"):WaitForChild("HelperKit"))

local function halfExtent(sz: Vector3, dir: Vector3): number
	return (math.abs(dir.X) * sz.X + math.abs(dir.Y) * sz.Y + math.abs(dir.Z) * sz.Z) * 0.5
end

-- Flush placement along local face normal (±X, ±Y, ±Z); embed > 0 hides seams
local function placeOnFace(
	parent: Instance, baseCF: CFrame, baseSz: Vector3, childSz: Vector3,
	normal: Vector3, embed: number?, props: { [string]: any }?
): Part
	local n = normal.Unit
	local cfg: { [string]: any } = if props then table.clone(props) else {}
	cfg.Parent, cfg.Size = parent, childSz
	cfg.CFrame = baseCF * CFrame.new(n * (halfExtent(baseSz, n) + halfExtent(childSz, n) - (embed or 0)))
	return HelperKit.part(cfg)
end

local function radialRing(cf: CFrame, n: number, r: number, fn: (CFrame, number) -> ())
	for i = 0, n - 1 do
		fn(cf * CFrame.Angles(0, (math.pi * 2 * i) / n, 0) * CFrame.new(0, 0, -r), i + 1)
	end
end
```

## 5. Four-Step Workflow
1. Set `W:D:H` bounds + 70% primary mass.
2. Attach 20% secondary connectors with `placeOnFace(..., 0.02)`.
3. Add bevels, collars, recessed seams, and negative-space cutouts.
4. Check front, side, 3/4, and top at 30 studs for gaps or boxy symmetry.
