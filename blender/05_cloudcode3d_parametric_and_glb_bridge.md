# CloudCode 3D Parametric Engine & GLB Bridge

Reference for CloudCode's built-in browser sculptor (`studio3d-parametric.js`, pure JS, MV3 CSP safe, zero external URLs) and its handoff to Blender or Roblox Studio.

## 1. Coordinate & Unit Standards
- **CloudCode 3D Studio:** `+Z` forward, `-Z` rear, `+Y` up (grounded cleanly at exact `Y = 0.000`), `+X` left / `-X` right.
- **Scale display:** `1 m = 3.57 studs` (`1 / 0.28`). When exporting GLB to Roblox Studio with `Scale Unit: Studs`, match dimensions explicitly via Blender or Studio scaling.
- **No dynamic code execution:** Specs are plain declarative JSON objects passed to `CCStudio3DParametric`.

## 2. Built-In Parametric Types (`addPart` / `+ Add → Parametric Models`)
| `type` (aliases) | Builder | Key Options |
|---|---|---|
| `vehicle` (`racecar`, `car`) | `buildVehicle` | `archetype`, `length`, `width`, `bodyColor`, `accentColor`, `wing`, `spokeStyle` |
| `airfoilwing` (`wing`) | `buildAirfoilWing` | Chord, span, sweep, endplates, dihedral, mounts |
| `weapon` (`blade`) | `buildWeapon` | `kind`: `sword`, `katana`, `greatsword`, `axe`, `spear`, `dagger`; `length` (`0.30–4.50`) |
| `architecture` (`structure`) | `buildArchitecture` | `kind`: `tower`, `temple`, `archway`, `sci_fi_pod`; `stories`, `primary`, `trim`, `accent` |
| `tree` (`foliage`, species) | `buildTree` | `species`: `oak`, `pine`, `sakura`, `autumn`, `willow`, `palm`, `dead`, `stylized` |

**8 Vehicle Archetypes:** `f1_openwheel`, `le_mans_lmp`, `gt_coupe`, `hypercar`, `muscle`, `rally_hatch`, `cyberpunk`, `offroad_buggy`.

## 3. Minimal Declarative JSON Examples
```json
{ "type": "vehicle", "archetype": "gt_coupe", "name": "GT_Supercar", "pos": [0, 0, 0] }
{ "type": "weapon", "kind": "katana", "length": 1.38, "name": "Katana", "pos": [0, 0, 0] }
{ "type": "architecture", "kind": "temple", "name": "Temple", "pos": [0, 0, 0] }
{ "type": "tree", "species": "sakura", "name": "SakuraTree", "pos": [0, 0, 0] }
```
*Note: Transform keys (`pos`, `rot`, `scale`, `name`, `visible`, `children`) are stripped before caching `userData.parametricSpec` so re-edits keep world placement intact.*

## 4. Portable Blender & GLB Pipeline
- CloudCode's optional **Portable Blender 4.5.3 LTS** installer (Settings → Studio → *Download Portable Blender*) connects headless Blender tools without affecting system installs; **never** auto-downloads.
- **Recommended pipeline:** Parametric draft in **3D Studio** → export **GLB** → refine/unwrap/bake/rig in **Blender** (follow `blender/01`–`04`) → validate (`A15–A18`, `<= 20k` tris, `1` UV, `1` mat) → import into **Roblox Studio** (`Use Imported Pivot: ON`, `Merge Meshes: OFF`).
