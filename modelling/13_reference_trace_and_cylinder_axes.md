# Reference-Matched Block Builds & Axis Conversion

Use when recreating an object from orthographic/perspective reference views in Roblox Studio (or exporting Blender blocks to Luau). Distilled from `trace-build` methodology.

## 1. Blender ↔ Roblox Axis & Cylinder Rule
- Blender `front` looks from `-Y` (`+Z` up). Roblox `front` looks from `+Z` (`+Y` up).
- **Cylinder orientation trap:** Roblox `Enum.PartType.Cylinder` runs along **local `X`**, while upright cylinders/columns run along world **`Y`** (Blender `Z`). Always swap `Size.X`/`Size.Y` and rotate **`CFrame.Angles(0, 0, math.pi / 2)`**:
```lua
local part = Instance.new("Part")
if shape == "Cylinder" then
	part.Shape = Enum.PartType.Cylinder
	cf = cf * CFrame.Angles(0, 0, math.pi / 2)
	size = Vector3.new(s.Y, s.X, s.Z) -- length on X!
elseif shape == "Ball" then
	part.Shape = Enum.PartType.Ball
end
part.Size, part.CFrame = size, cf
```
- Use `Enum.SurfaceType.Smooth` on `TopSurface`/`BottomSurface` for clean modern block builds.

## 2. Build Order & Verification Discipline
1. **Mass first, detail last:** Largest bounding masses (`B01..`), then secondary forms, then trim/details. One logical part/mirrored pair per verification pass.
2. **Evidence tags on every claimed spec:**
   - **`M`** measured (pixels, ratios, counted seams)
   - **`V`** visually observed
   - **`I`** inferred/estimated
   - **`X`** unobservable (hidden back/underside — never invent as fact)
3. **Count repeated parts from seams, not guesses:** Zoom in across 2–3 horizontal bands and trust the count where bands agree (flanks bunch up in perspective).
4. **Proportions are coupled:** Narrowing barrel/vase ends shrinks rim ellipses and alters apparent aspect ratio — compensate center radius in the same pass.
5. **Freeze acceptance gates before detailing:** Target silhouette overlap `IoU >= 0.93`, aspect error `<= 3%`, palette `ΔE <= 12`. Never loosen a gate to claim a pass.

## 3. Shading & Color Measurement Traps
- **Per-channel median color only:** Never sort pixels by `r + g + b` to pick a median — grey iron and brown rust can share the same sum and return the wrong hue. Compute medians separately for `R`, `G`, `B`.
- **Smooth vs flat normal ridges:** Flat silhouette checks hide bad shading. After assembling curved multi-part rings (barrels, domes, arches), inspect shaded renders: smooth only outer/inner curved faces, keep end caps and seam sides **flat**.
- **Clean Studio capture backdrop:** Frame orthographic comparison with narrow `FOV = 4°`, `dist = (span / 2) / tan(rad(fov / 2))`, and a flat temporary magenta backdrop (`Color3.fromRGB(255, 0, 255)`, `Neon`), then delete the backdrop after verification.
- **No invented relief:** Do not add bevels, bumps, grooves, or gaps absent from the reference. Use fine seams or materials instead of noisy geometry.
- **3 failed nudges = change method** (split block, switch primitive, re-measure) instead of repeating small offsets.
