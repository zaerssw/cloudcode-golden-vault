# Layered Fur, Manes & Plate Armour

## When to Use
Creatures/bosses with fur tufts, manes, feathered mantles, stone/metal plates, or heavy scales. Avoid smooth single skins and uniform brick walls.

## Surface-Seated Fur / Mane Tiers
1. Build the **dark inner core/hump** first (mane-free body).
2. Sample/ray-cast the real outer surface from behind and above on a regular grid; **smooth the height field** and derive normals from the smoothed field (raw hit normals cause self-intersecting sheets!). Re-sample whenever the body changes.
3. Build back tiers as **overlapping skins** (5-point columns: `top, mid, hem, mid_under, top_under`) plus roof bridge tiers and drooping head arcs.
4. **Prevent self-intersection:**
   - Use **one average lift direction per tier** and uniform lift across columns.
   - Pull hem ends back slightly (curl) instead of holding full lift.
   - Minimum **5 tufts per arc**; never start a tier right across a sharp surface fold.
5. **Hem shapes:** rounded = 4 cols/tuft (`sin(pi*u)^p`, `p=0.35` back / `0.6` head, valley `0.4–0.6`); pointed = 2 cols/tuft.
6. **Natural termination:** follow a soft V end line and shrink whole tufts near the edge instead of slicing mid-tuft.
- Reject/rebuild any tier reporting self-intersection (failed tiers leave bare core patches).

## Plate Armour (Three-Way Lesson)
| Approach | Result |
|---|---|
| Few big blocks on a smooth body | Weak silhouette — loses reference form |
| Even grid of bevelled bricks | Reads like a LEGO wall, not armour |
| **Individual traced plates over dark core** | **Best — crisp seams & true silhouette** |

1. Define plate facets with **clear depth tiers** (one solid per drawn plate; keep gaps under curled tails open).
2. Build a **dark core slightly narrower than target outline** (torso slightly tighter than limbs) so plates sit flush and the core only peeks through seams.
3. End torso cleanly over hind legs and grow the tail from inside the rear hip core.
4. Seat every plate so edges never poke through the opposite side or hover over seams.

## Flat Stud Style (Optional)
- Sample **flat colour per part** (no vertex blending/gradients across seams); glow only on eyes/gems.
- Consistent **planar stud scale** across the entire model (e.g. `0.2` world units/stud, ~2 studs per tuft); in Roblox use `SurfaceAppearance` with `ColorMap` + part `Color` and verify studs stay visible on light surfaces in a Studio screenshot.
- If a previewer renders dark (~0.7×), lift sampled tones slightly and re-check against reference.
