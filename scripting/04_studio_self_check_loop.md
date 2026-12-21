# Studio Post-Generation Self-Check Loop

Run this fast, repeatable 4-gate check immediately after generating any Roblox build or script—before handing it to the user or finishing a turn.

## Gate 1: Compile & Syntax Check (`loadstring`)
Verify zero Luau syntax errors before mutating `Workspace`:
```lua
--!strict
local function verifySource(src: string): (boolean, string?)
	local fn, err = loadstring(src)
	if not fn then
		return false, tostring(err)
	end
	return true, nil
end
```
Check Output panel / `execute_luau` return value for `attempt to perform arithmetic on nil`, `not a valid member`, or `Enum ... is not a valid`.

## Gate 2: Nil-Guard & API Sanity Check
Audit every generated block against these quick rules:
- [ ] Every `FindFirstChild(...)` is nil-checked before indexing properties or `.CFrame`.
- [ ] `Instance.new("ClassName")` uses **1 argument** only; `.Parent` is assigned **last**.
- [ ] Only valid `Enum.Material` values used (`Slate`, `Metal`, `Basalt`, `Fabric`, `Wood`, `Glass`, `Neon`, etc.).
- [ ] `HelperKit.uprightCylinder` receives `Vector3` bottomPos, numeric `radius` & `height`, `Color3`.
- [ ] Zero fake `rbxassetid://<ID>` strings and zero `.Position` writes on `PointLight` or `Sound`.
- [ ] Every `RBXScriptConnection` and temporary VFX instance is cleaned via Trove or `HelperKit.cleanup`.

## Gate 3: Grounding & Flag Check (Data-Driven)
Run a 10-line verification snippet on generated models:
```lua
--!strict
local function auditModel(model: Model, floorY: number)
	local cf, size = model:GetBoundingBox()
	local bottomY = cf.Position.Y - size.Y * 0.5
	local gap = bottomY - floorY
	print(string.format("%s | parts=%d | gap=%.3f", model.Name, #model:GetDescendants(), gap))
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and not d.Anchored then
			warn("Unanchored static part:", d:GetFullName())
		end
	end
end
```
Target: `|gap| <= 0.15` studs (small negative `-0.3` OK for embedded rocks/trees; **> +0.20 = floating bug!**).

## Gate 4: `screen_capture` + 1-Turn Visual Fix Criteria
Capture **1 clear 3/4 view** (plus close-up if hero prop/weapon) and evaluate with Vision (e.g., Gemini Vision) using 5 binary checks:
1. **Grounded**: No floating base, no sunken doorway/pedestal.
2. **Silhouette**: Reads clearly from 30–40 studs; not a bare box/cylinder blob.
3. **Proportions**: R15 scale sane (doorway clears avatar, blade/guard balanced).
4. **Lighting & Bloom**: Subject lit cleanly; zero blinding white neon washout or pitch-black faces.
5. **Seam / Z-fight**: No flickering coplanar faces, gaps at corners, or sideways cylinders.

**Fix rule**: If ANY check fails, apply **one targeted patch** fixing only the failed coordinates/values, then re-capture once to verify. Do **not** regenerate the entire scene from scratch!
