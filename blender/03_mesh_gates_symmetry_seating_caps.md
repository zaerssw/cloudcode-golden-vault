# Procedural Mesh Gates (A15–A18): Symmetry, Seating & Caps

Four automated geometry checks that catch the top defects in AI-generated and scripted Blender models (CC BY 4.0, adapted from LihFolk V2). Run after `finish()` (transforms applied, modifiers evaluated) and **before** visual review.

## A15 — Symmetry (`<= 1%` Error)
- Symmetric props (shields, badges, sword flats, bottles) must match across the mirror axis within **`1%` of bounding-box size**.
- **Measure:** max distance from each vertex's mirror image to its nearest vertex / bbox size.
- **Author half + mirror.** Do not place both sides free-hand.
- **Primitive trap:** Centered Blender icospheres are **not** X-mirror-symmetric (`~0.7%` error). Ring blobs using angles `(i + 0.5) / n` with even `n` measure `0.0`.
- **Lighting illusion:** Directional Workbench shading can make a perfectly symmetric badge look tilted — trust the outline + metric over one-sided shadows.

## A16 — Alignment & Seating (`<= 2%` Error)
- Centered features (emblems, gems, guards, blades on grips) must sit within **`2%`** of parent center/axis. Seated parts must touch with no gap and no deep burial.
- **Center by math, not eye:** Use bbox center for rectangles, **area centroid** for tapered shapes (e.g., star on a heater shield). Align blade base midpoint directly on grip axis.
- **Build accents from parent vertices:** Re-sweeping a gold trim separately along the same curve floats (`~0.045` studs) because rotation-minimizing frames start differently. Read rim vertices straight from the parent shell and nudge outward **`0.02`** so cleanup won't weld them.

## A17 — Zero Self-Intersection Inside a Shell
- Separate intentional overlapping shells are fine; **one shell folding through itself is a fail**.
- **Folded sweep profiles:** Keep inner features (fullers, inlays) strictly inside their flat:
  `innerWidth = 0.6 * min(center - leftEdge, rightEdge - center)`
- **Inset order:** Never inset an already-rounded outline (corners fold back). Inset the **sharp** outline first, then round both.
- **Coincident poles:** Two lathes sharing a pole weld during cleanup — offset by **`0.03`**.

## A18 — Clean Planar Caps
- Flat caps must have zero overlapping, folded, or degenerate triangles.
- **Concave outlines** (stars, crosses, gears): bmesh's default `BEAUTY` n-gon fill places triangles *outside* the outline. Use **ear clipping** so every triangle stays inside.
- **Bevelled pole fans** create n-gons — triangulate *after* beveling.

## Review Gate
- Any A15–A18 failure caps QA at `5/10` and blocks shipping.
- Whole-object renders hide tiny cap flaws: render **`512px` close-ups** centered on emblems, caps, pommels, and joints in both **studio** and **flat** light.
- Pass numeric A15–A18 results alongside renders so reviewers verify claims directly.
