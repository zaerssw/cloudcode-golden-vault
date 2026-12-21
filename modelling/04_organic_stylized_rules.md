# Organic Stylized Rules (Rocks, Trees & Foliage)

Avoid boxy blobs, identical clones, and bare smooth spheres. Stylized nature reads via crisp facet planes, tapered silhouettes, and asymmetric clusters.

## Low-Poly Stylized Rocks
Build boulders from **3–6 overlapping parts**:
- Wide flat-bottomed core (`Slate`/`Rock`), embedded **`0.2–0.5` studs** into ground so slopes never gap.
- Layer 2–4 tilted `WedgePart` and stretched `Part` facets at varied pitch/yaw (`12°–42°`).
- **Strata rule**: Lean facets roughly parallel (`15°–25°`) so rock clusters share one geological flow.
- **Color shift**: Vary HSV value `±8%` and hue `±4°` per rock.

## Stylized Trees (Tapered + Asymmetric)
- **Root flare**: 2–3 angled `WedgePart` roots gripping below `floorY`.
- **Tapered trunk**: 3–4 stacked `HelperKit.uprightCylinder` segments (`75–82%` radius taper, `0.2–0.5` stud lateral offset).
- **Canopy clusters**: **5–9 varied masses** (1 hero crown + 2–3 secondary + small skirts). Never align symmetrically!
- **Color gradient**: Lower shade darker (`RGB(48,94,54)`), top sun-facing tufts warmer (`RGB(94,148,66)`). Use `Grass`/`LeafyGrass`.

## Compact Tree Snippet (`HelperKit`)
```lua
--!strict
local function buildTree(parent: Instance, groundPos: Vector3, seed: number, HelperKit: any): Model
	local rng, m = Random.new(seed), Instance.new("Model")
	m.Name = "StylizedTree"
	local bark = Color3.fromRGB(92, 66, 48)
	local leafDark, leafLit = Color3.fromRGB(48, 94, 54), Color3.fromRGB(94, 148, 66)
	local pos, r = groundPos - Vector3.new(0, 0.3, 0), rng:NextNumber(0.85, 1.05)
	for i = 1, 4 do
		local h = rng:NextNumber(2.2, 2.9)
		local seg = HelperKit.uprightCylinder(m, pos, r, h, bark, Enum.Material.Wood)
		seg.CastShadow, seg.CanCollide = true, (i == 1)
		pos += Vector3.new(rng:NextNumber(-0.35, 0.35), h - 0.15, rng:NextNumber(-0.35, 0.35))
		r *= 0.78
	end
	local puffs = {
		{ Vector3.new(0, 1.2, 0), Vector3.new(6.8, 4.2, 6.2), true },
		{ Vector3.new(2.4, 0.3, 1.1), Vector3.new(4.6, 3.2, 4.4), false },
		{ Vector3.new(-2.1, 0.5, -1.3), Vector3.new(4.2, 3.0, 4.6), false },
		{ Vector3.new(0.6, 2.8, -0.5), Vector3.new(3.8, 2.6, 3.6), true },
	}
	for i, sp in puffs do
		local cf = CFrame.new(pos + sp[1]) * CFrame.Angles(rng:NextNumber(-0.2, 0.2), rng:NextNumber(0, math.pi), rng:NextNumber(-0.2, 0.2))
		HelperKit.part({
			Parent = m, Name = "Canopy" .. i, Shape = Enum.PartType.Ball, Size = sp[2] * rng:NextNumber(0.9, 1.12),
			CFrame = cf, Color = if sp[3] then leafLit else leafDark, Material = Enum.Material.Grass, CastShadow = true,
		})
	end
	m.Parent = parent
	return m
end
```
## Anti-Clone & Collision Rules
- Randomize **yaw (`0–360°`)**, **scale (`0.80–1.25×`)**, and **tilt (`±6°`)** per placement.
- Cluster foliage in **odd clumps (3, 5, 7)** with open sightline lanes between groups.
- Keep foliage `CanCollide = false` so players never snag on leaves.
