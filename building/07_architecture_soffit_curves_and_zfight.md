# Stylized Architecture, Soffits & Perspective Traps

Use for multi-angle buildings, shrines, pagodas, temples, gates, and reference-matched structures. Distilled from `building-expert` (MIT).

## 1. Grounding & Z-Fighting Prevention
- **Never place a base slab top exactly at `Y = 0`** if a floor grid or baseplate shares `Y = 0` — it z-fights immediately. Offset the top/plinth **`+0.05` to `+0.15` studs** (about `1 cm` in Blender meters) cleanly above the reference plane.
- Build structural hierarchy cleanly by sub-group: `Base`, `Deck/Plinth`, `Walls/Columns`, `Brackets/Trim`, `Roof`, `Gate/Props` so rebuilding one layer never wipes the others.
- Share one explicit constants table at the top of the builder (center X, bay width, deck height, stair run, eave overhang) so deck, stairs, columns, and ridge stay mathematically aligned.

## 2. Roof, Eave & Soffit Anatomy (Avoid "Flat Wedge" Look)
- **Thick roof mass, flatter soffit:** Real traditional/stylized roofs show a flatter underside (soffit/rafters) than the steep top slope. If rafter ends stick out under a thin wedge, the building reads like cardboard.
- **Layered curved profiles:**
  - Upper gable sag (concave): `zSag = sag * math.sin(math.pi * t)` (`t = 0..1` ridge to mid-slope).
  - Eave corner upsweep (`sori`): `zLift = sori * (t * t)` over the outer `25%–35%` corner span.
  - Hip roof connects outer eave rectangle cleanly to inner ridge rectangle; cut corner rafters along the hip diagonal.
- **Bracket stack under eaves:** Place a repeating beam/block rhythm (`pillar cap -> cross-arm -> purlin -> rafter tails`). Even minimal `3`-part stepped brackets dramatically upgrade silhouette readability.
- **Detail checklist:** Recessed lattice/mullion windows, framed paneled doors with lintel/frieze, upturned ridge finials/ornaments, barge boards, and matching posts on entry gates.

## 3. Hidden Sides & Perspective Verification Traps
- **Always build all 4 sides:** Back wall, far gable, rear railing, rear roof slopes, and underside overhang. Capture at least one rear/back-left angle to confirm no missing faces or open gaps.
- **Perspective shift trap:** Points **closer** to the camera project **away** from the image center (principal point). Example: a hanging plaque whose top appears shifted toward the edge is leaning *backward*, not forward — never guess tilt direction from a single crop without checking depth.
- **Cropped screenshot trap:** A cropped viewport image is **not** centered on the optical axis (`cx, cy` shift matters more than focal length when matching edges).
- **Curvature trap:** Check concave vs convex curves from zoomed slope measurements (top/mid/bottom tangents), not eyeballing from afar.
- **Orthogonal VP check:** On level vertical-post photos, plumb verticals mean pitch/roll `≈ 0`; horizon row = principal-point row.
