# Props: Pedestals, Crates, Barrels & Lanterns

Floating or sunken props break immersion immediately. Compute every stacked `Y` coordinate from `floorY`—never guess offsets.

## Grounding Math (Mandatory)
- **Axis-aligned part on `floorY`**: `centerY = floorY + size.Y * 0.5`
- **Next stacked tier**: `nextFloorY = centerY + size.Y * 0.5`
- **Z-rotated part (`theta`)**: half-height ≈ `0.5 * (size.X * |sin θ| + size.Y * |cos θ|)`
- **Upright cylinder**: `HelperKit.uprightCylinder(parent, Vector3.new(x, floorY, z), r, h, col, mat)` seats the base flush at `floorY` and handles Roblox's local-X cylinder axis.

## Grounded Pedestal (~3.15 studs)
Stepped tiers: Plinth (`4.2×0.45`, `Slate`) -> Bevel (`3.5×0.25`, `Granite`) -> Shaft (`2.1×2.0`, `Basalt`) + proud `0.08` `Neon` rune band -> Cap (`2.9×0.35`, `Slate`) -> brass Collar (`2.5×0.10`, `Metal`).

```lua
--!strict
local function buildPedestal(parent: Instance, floorPos: Vector3, HelperKit: any): Model
	local m = Instance.new("Model")
	m.Name = "RunePedestal"
	local y = floorPos.Y
	local function tier(n: string, w: number, h: number, c: Color3, mat: Enum.Material)
		HelperKit.part({
			Parent = m, Name = n, Size = Vector3.new(w, h, w),
			Position = Vector3.new(floorPos.X, y + h * 0.5, floorPos.Z),
			Color = c, Material = mat, CanCollide = true, CastShadow = true,
		})
		y += h
	end
	tier("Plinth", 4.2, 0.45, Color3.fromRGB(72, 76, 86), Enum.Material.Slate)
	tier("Bevel", 3.5, 0.25, Color3.fromRGB(96, 100, 112), Enum.Material.Granite)
	local sy = y
	tier("Shaft", 2.1, 2.00, Color3.fromRGB(54, 58, 68), Enum.Material.Basalt)
	HelperKit.part({
		Parent = m, Name = "RuneBand", Size = Vector3.new(2.16, 0.08, 2.16),
		Position = Vector3.new(floorPos.X, sy + 1.0, floorPos.Z),
		Color = Color3.fromRGB(90, 200, 255), Material = Enum.Material.Neon,
	})
	tier("Cap", 2.9, 0.35, Color3.fromRGB(72, 76, 86), Enum.Material.Slate)
	tier("Collar", 2.5, 0.10, Color3.fromRGB(185, 148, 76), Enum.Material.Metal)
	m:SetAttribute("TopY", y)
	m.Parent = parent
	return m
end
```

## Chamfered Crates & Barrels
- **Crate (`3×3×3`)**: Dark `WoodPlanks` inner core (`2.7`) framed by 12 outer `Wood` edge beams (`0.30` thick) + diagonal brace (`0.22`). Never use a bare brown cube.
- **Barrel (`r=1.05, h=2.9`)**: 3 stacked upright cylinders (ends `r=0.92`, belly `r=1.08`, `Wood`) + 2–4 thin `Metal` iron hoops (`r+0.04, h=0.14`).

## Lantern Recipe
- **Frame**: Base (`0.60×0.12`), 4 dark `Metal` corner posts (`0.08×1.0`), sloped cap (`0.78×0.18`), top ring.
- **Core & Light**: Translucent `Glass` box (`0.42`) + inner `Neon` ember (`0.22`). Parent `PointLight` directly to the core `Part` (`Range=16–22`, `Brightness=1.6–2.4`, `RGB(255,196,120)`). Never set `.Position` on `PointLight`.
