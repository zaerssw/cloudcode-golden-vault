# Biome Composition & Performance Budgets

Structure every playable zone in clear depth layers and respect tight part, light, and physics budgets so maps run smoothly on desktop and mobile alike.

## Three-Layer Scene Composition
1. **Focal Landmark (1 per zone, 80–220 studs away)**: Tallest, highest-contrast silhouette (tower, ruined gate, giant crystal tree, lighthouse). Players should always know where they are by rotating the camera.
2. **Midground Anchors (20–80 studs)**: Bridges, shrines, cottages, rocky arches, and clustered trees guiding movement along winding sightlines (avoid dead-straight flat corridors).
3. **Framing Silhouettes (0–20 studs & map edges)**: Cliffs, low walls, ruins, or dark tree trunks flanking spawn views and hiding flat horizon cutoffs.

## Terrain / Grounding Hygiene
- Place **stepped elevation changes** (2–8 stud terraces, ramps, stairs) so combat arenas read vertically.
- Embed rocks, tree trunks, and cliff walls **`0.2–0.8` studs below** `floorY` so sloped ground never shows floating seams.
- Keep main paths wider than **12 studs** outdoors (**8 studs** indoors) with contrasting material (`Cobblestone`/`Pavement`/`Sand` vs `Grass`).

## Practical Performance Budgets (60 FPS Target)
| Metric | Small Room | Medium Biome | Q10 Mobile Ceiling |
|---|---|---|---|
| BaseParts (total) | 400–1,200 | 1,500–3,500 | `<= 6,000` unstreamed |
| Triangle est. (`MeshPart`) | `< 150k` | `< 400k` | `<= 500,000` tris |
| Drawcalls / Moving assemblies | `< 200` / `< 20` | `< 350` / `< 40` | `<= 500` / `40–60` max |
| Client RAM / Network | — | — | `< 1.3 GB` / `< 50 KB/s` |
| Dynamic Lights | 4–12 | 12–28 | `<= 4` `Shadows = true` nearby |
| Active `ParticleEmitter`s | 6–14 | 15–30 | Throttle `Rate` (`8–25/s` ambient) |

Per Roblox staff guidance (MrChickenRocket), batch moving part transforms with `WorldRoot:BulkMoveTo` and avoid `> 3` stacked transparent layers.

## Instance Flag Standards
Apply strict flags on **every** generated static part (see `HelperKit.part` defaults!):

| Part Category | `Anchored` | `CanCollide` | `CastShadow` | `CanQuery` / `CanTouch` |
|---|---|---|---|---|
| Floors, walls, stairs, cliffs | `true` | `true` | `true` | `true` / `false` |
| Small trim, gems, leaves, rugs | `true` | `false` | `false` | `false` / `false` |
| Hero weapon/tree canopy | `true` | `false` | `true` | `false` / `false` |
| Invisible player barriers | `true` | `true` | `false` | `false` / `false` |
| VFX anchors / hitboxes | `true` | `false` | `false` | `false` / `false` |

## Streaming & Organization
- Group static zones into named `Folder`s inside `Workspace` (`Map_Hub`, `Map_Ruins`, `Props`, `LightingZones`, `VFX_Runtime`).
- Use `Workspace.StreamingEnabled = true` with `StreamingTargetRadius = 512–1024` for large worlds.
- Reuse modular templates via `Clone()` and slight yaw/scale variation rather than duplicating unique micro-parts.
