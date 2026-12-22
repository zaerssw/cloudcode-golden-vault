# Blender → Roblox Export, Limits & Pivot Fixes

Pre-export validation, FBX vs GLB settings, Studio 3D Importer options, and measured pivot fixes (CC BY 4.0, adapted from LihFolk V2).

## 1. Hard Roblox Limits
| Check | Limit |
|---|---|
| Triangles / mesh | `20,000` (UGC accessories: `4,000`, `1` mesh, watertight) |
| UV maps / materials | `1` UV set (`0..1`), `1` material per MeshPart |
| Texture resolution | Plan `1024×1024` UV maps (`4096` upload cap; `.png`/`.jpg`/`.tga`/`.bmp`) |
| Rigged transforms | Bones frozen, scale `1`, rot `0`, root at origin |
| Formats | `.glb`/`.gltf` (static props/kits), `.fbx` (rigs/legacy add-ons), `.obj` |

## 2. Blender Pre-Export Checklist
- **Apply scale & rotation** (`Ctrl+A -> Scale/Rotation`). Use **`1` Blender unit = `1` stud** and importer `Scale Unit: Studs` (avoids `0.28 m` / `100×` errors).
- **Place origin intentionally** (bottom-center for grounded props/trees). Keep one consistent forward axis across a kit.
- **Normals outward** (`Face Orientation`: blue out, red in; `Shift+N`), `Merge by Distance`, remove interior/non-manifold faces.
- Separate parts only when they move independently; apply modifiers (`Mirror`, `Bevel`, `Solidify`) or enable `Apply Modifiers`.

## 3. Export Settings
- **GLB (default for static props & kits):** Format `GLB`, Include selected, `+Y Up`, Apply Modifiers, UVs, Normals, embedded materials/textures. Vertex colors only if used.
- **FBX (rigs & add-on pipelines):** `Path Mode: Copy` + Embed Textures, `Apply Scalings: FBX Unit Scale`, `Add Leaf Bones: OFF`, `Bake Animation: OFF` unless exporting anims.

## 4. Studio 3D Importer Settings
- Set explicit **Name** (GLBs otherwise import as `Scene`).
- `Upload to Roblox`: **OFF while iterating**, ON for final. Owner = experience owner/group.
- `Use Imported Pivot: ON`, `Merge Meshes: OFF` (preserves part names/pivots), `Scale Unit: Studs`.
- Read warnings panel every time (missing textures, tris, non-manifold).

## 5. Measured Pivot Traps & Reset Snippet
- Upload add-ons can leave **rotated `PivotOffset`** on parts; reset to `CFrame.new()`.
- When **`Model.PrimaryPart` is set, writing `Model.WorldPivot` is ignored** — set `PrimaryPart.PivotOffset` instead.
- `PivotTo` with a mirrored `CFrame` does **not** mirror geometry — mirror in Blender.
```lua
--!strict
local function resetAndGroundPivots(root: Instance)
	for _, m in root:GetChildren() do
		if not m:IsA("Model") then continue end
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") then d.PivotOffset = CFrame.new() end
		end
		local cf, size = m:GetBoundingBox()
		local bottom = cf * CFrame.new(0, -size.Y / 2, 0)
		if m.PrimaryPart then
			m.PrimaryPart.PivotOffset = m.PrimaryPart.CFrame:ToObjectSpace(bottom)
		else
			m.WorldPivot = bottom
		end
	end
end
```
