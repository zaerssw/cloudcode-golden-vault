# Silhouette & Proportions (Roblox Modelling)

Readable silhouettes beat high part counts. If a blacked-out outline of the model is unclear at 40 studs, fix the proportions before adding detail.

## Studs-Per-Meter Scale
- **1 meter ≈ 3.57 studs** (Roblox default character scale).
- **R15 Avatar**: ~5.0 studs tall, ~2.0–2.5 studs shoulder width, eye height ~4.4 studs.
- **Hand grip diameter**: 0.22–0.32 studs; weapon handles 0.24–0.35 studs thick.
- **Step/kerb height**: 0.5–1.0 studs (default hip/jump clears comfortably).
- **Hero prop height**: 0.6×–1.4× R15 (3–7 studs); boss weapons up to 1.6× R15 (8 studs).

## Rule of Thirds (Vertical & Horizontal)
Split every hero asset into asymmetric zones instead of 50/50 halves:
- **Primary mass (~55–65%)**: Defines the object class (blade body, torso, pedestal shaft).
- **Secondary mass (~25–35%)**: Breaks symmetry and gives function (crossguard, base plinth, roof overhang).
- **Accent mass (~10–15%)**: Focal hook that draws the eye (pommel gem, lantern finial, crest).

Avoid stacking equal-height blocks. Use ratios like `1 : 1.6 : 2.6` or `3 : 2 : 1` for tier heights and flange widths.

## Big–Medium–Small Detail Hierarchy
Group detail so the eye always has visual rest:
- **Big (70% area)**: Clean primary silhouette volumes. Keep faces calm and readable.
- **Medium (20% area)**: Chamfers, collars, buttresses, strap bands, stepped bases.
- **Small (10% area)**: Rivets, rune seams, wrap rings, finials. Cluster near joints/corners—never sprinkle evenly across flat surfaces.

## Bevel & Trim Layering
Hard 90° edges look flat under Roblox lighting. Layer stepped parts (`0.04–0.15` stud inset/outset) instead of single boxes:
- **Recessed seam**: Core darker part inset `0.06` studs behind two outer plates (`Slate`/`Metal`).
- **Chamfer lip**: Thin `WedgePart` or `45°` rotated trim bar bridging two perpendicular faces.
- **Collar/flange**: Slightly wider `0.1–0.2` stud ring where two materials meet (wood-to-metal, stone-to-brass).
- **Z-fighting rule**: Offset overlapping coplanar faces by at least `0.02` studs on every axis.

## Part Budget & Flags
- Small prop: 6–18 parts | Hero weapon: 16–35 parts | Landmark statue/shrine: 40–90 parts.
- Set `Anchored = true` for static display; `CanCollide = true` only on simple bounding/structural cores, `false` on trim/gems.
- Enable `CastShadow = true` only on big/medium silhouette parts (`HelperKit.part` defaults `CanCollide`, `CanQuery`, `CanTouch`, `CastShadow` to `false` for fast decorative pieces).

## Quick Silhouette Check
1. View from **front, side, 3/4, and top-down** at 25–40 studs.
2. Verify clear **negative space** (gaps inside handles, guards, arches).
3. Confirm no equal-sized stacked boxes and material contrast separates zones.
