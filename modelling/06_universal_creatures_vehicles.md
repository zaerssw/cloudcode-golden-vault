# Universal Creatures & Vehicles (Blueprints)

Scale every creature or vehicle by height `H` or length `L`. Break boxy blobs with `WedgePart`, `CornerWedgePart`, `Enum.PartType.Cylinder`, and `Enum.PartType.Ball` transitions.

## 1. Creature Anatomy Ratios
| Type | Core Ratio | Limbs / Span | Silhouette Cue |
|---|---|---|---|
| **Biped** (`H`) | Pelvis `0.14H`, torso `0.38H`, head `0.14H` | Legs `0.48H` (thigh:shin `1:1.05`); shoulders `1.25–1.5×` hips | S-curve spine: pelvis `+6°`, chest `-8°`, neck `+5°` |
| **Quadruped** (`L`) | Chest `1.25×` deeper than waist; wheelbase `0.55–0.70L` | Rear hock back-forward-down | Neck `+25°–40°`, tail `0.4–0.9L` |
| **Winged** (`L`) | Deep keel chest anchoring wide roots | Spars `1:1.2:1.5`; span `2.2–3.2× L` | Trailing fanned `WedgePart` membranes (`0.05` thick) |

Bridge shoulders, elbows, hips, and knees with `Enum.PartType.Ball` (`dia = 1.05–1.15×` limb end, `0.05` overlap) so poses never crack.

## 2. Vehicle, Hovercraft & Mech Ratios
| Class | Proportions | Key Transitions |
|---|---|---|
| **Land** (`L,H`) | Wheelbase `0.58–0.65L`; clearance `0.10–0.16H` (off-road `0.22–0.28H`); nose:cabin:deck `1:3.2:1.1` | `30°–50°` windshield wedge, `15°–30°` deck, wheel wells `wheelR+0.20` + flared arches |
| **Hover** (`L,W`) | Skirt `+15%` past hull; gap `0.08–0.14L` | `CornerWedgePart` prow; thruster pods pitched `5°–12°` down |
| **Mech** (`H`) | Torso `1.5×` pelvis width; legs `0.52–0.58H` | Recessed cockpit; pauldrons outset `0.25–0.40` studs |

## 3. Anti-Blob Rules
- **Slopes/tapers**: `Instance.new("WedgePart")` and `Instance.new("CornerWedgePart")`.
- **Axes/barrels/necks**: `HelperKit.uprightCylinder` (vertical) or cylinder rotated `CFrame.Angles(0, math.pi * 0.5, 0)` (point-to-point, since local X is the cylinder axis).
- **Wheels/turbines**: Cylinder `Vector3.new(width, dia, dia)` + proud hubcap (`+0.04`).

## 4. Point-to-Point Limb & Wedge Helper
```lua
--!strict
local HelperKit = require(game:GetService("ReplicatedStorage"):WaitForChild("HelperKit"))

local function addLimb(parent: Instance, a: Vector3, b: Vector3, r: number, col: Color3, mat: Enum.Material): Part
	local len = math.max(0.05, (b - a).Magnitude)
	local seg = HelperKit.part({
		Parent = parent, Name = "Limb", Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(len, r * 2, r * 2),
		CFrame = CFrame.lookAt((a + b) * 0.5, b) * CFrame.Angles(0, math.pi * 0.5, 0),
		Color = col, Material = mat, CastShadow = true,
	})
	HelperKit.part({
		Parent = parent, Name = "Joint", Shape = Enum.PartType.Ball,
		Size = Vector3.new(r * 2.15, r * 2.15, r * 2.15), Position = a, Color = col, Material = mat,
	})
	return seg
end

local function addWedge(parent: Instance, cf: CFrame, sz: Vector3, col: Color3, mat: Enum.Material): WedgePart
	local w = Instance.new("WedgePart")
	w.Size, w.CFrame, w.Color, w.Material = sz, cf, col, mat
	w.Anchored, w.CanCollide, w.CanQuery, w.CanTouch, w.CastShadow = true, false, false, false, true
	w.Parent = parent
	return w
end
```
