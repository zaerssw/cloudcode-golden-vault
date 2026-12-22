# Blender 5 Headless Python (`bpy`/`bmesh`) Gotchas

Traps hit running `blender -b --factory-startup --python build.py` on Blender 5.x (CC BY 4.0, adapted from LihFolk V2). Guard version-sensitive sockets so scripts survive upgrades.

## 1. Material & Shader Sockets (5.x Renames)
- **`Principled BSDF`:** Use `Emission Color` + `Emission Strength` (not `Emission`), `Coat Weight`, `Sheen Weight`, `Specular IOR Level`, `Transmission Weight`. Always check `if name in bsdf.inputs:` before assigning.
- **`Mix` node (`data_type = "RGBA"`):** Inputs `6` and `7` = A/B; output `2` = Result.
- World sky: gate HDRI vs flat backdrop using `Light Path -> Is Camera Ray`.

## 2. Rendering & Compositing Traps
- **`scene.node_tree` removed:** Create a `CompositorNodeTree` group, assign `scene.compositing_node_group`, and add output socket via `ng.interface.new_socket("Image", in_out="OUTPUT", socket_type="NodeSocketColor")`.
- **Glare node:** Properties moved to inputs (`gl.inputs["Type"]`, `"Threshold"`, `"Strength"`, `"Size"`, `"Quality"`). Explicitly set `Type = "Bloom"` (default changed to Streaks).
- **Engine enum:** Select `"BLENDER_EEVEE"` if present in enum, else `"BLENDER_EEVEE_NEXT"`.
- **Video export:** Set `scene.render.image_settings.media_type = "VIDEO"` (in `try`) *before* `file_format = "FFMPEG"`.
- **FX / fill lights:** Set `obj.visible_shadow = False` on glowing VFX meshes (ribbons/sparks); set `light.specular_factor = 0` on fill lights to avoid glossy floor blobs.
- **Workbench silhouette:** `light = "FLAT"`, `color_type = "SINGLE"`, black color, white bg, clear compositor group.

## 3. Geometry & Headless Context Safety
- **Prefer data APIs (`bpy.data`, `bmesh.ops`) over `bpy.ops.*`:** Many operators fail poll checks without a 3D viewport (e.g., `uv.sphere_project` fails headless — compute UVs from vertex coords directly).
- **Always flush `bmesh`:** Call `bm.to_mesh(mesh)` and `bm.free()` before exporting or rendering.
- **Post-delete face indexing:** After deletes/dissolves, `bm.from_mesh()` reuses freed slots. Tag old faces (`f.tag = True`) before joining; untagged faces are new.
- **Safe bevel/faces:** Pass `clamp_overlap=True` to `bmesh.ops.bevel`; wrap `bm.faces.new(...)` in `try/except ValueError` and **count/print skips**.
- **Rigid skinning shortcut:** One vertex group per separate part, then join — groups merge by name.
- **Loaded rig collections:** Link orphan collections to `scene.collection` and clear `exclude`/`hide_viewport` recursively on layer collections.

## 4. Process Hygiene
- **Never run `read_factory_settings` on a live Blender MCP session** — it wipes the user's open file. Build headless, then append.
- `--factory-startup` disables add-ons; call `addon_utils.enable(...)` explicitly if needed.
- **Seed RNG per asset** (hash of name), not once per batch. Resolve paths from `os.path.dirname(os.path.abspath(__file__))`. Purge orphan datablocks between batch builds.
