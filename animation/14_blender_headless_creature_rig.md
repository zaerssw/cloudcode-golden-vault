# Blender Headless Creature Rig & Clips

## When to Use
Animating multi-part creatures, bosses, mounts, or pets via **headless Blender** (`blender -b --factory-startup`, zero GUI memory overhead) and exporting clips to Roblox/GLB.

## Rig Spec Structure
1. **Joints (`name, parent, pivot`):** derive pivots directly from actual mesh bounds/endpoints — never eyeball coordinates.
2. **Part → joint assignment:** rigid-assign each named part by centroid/name; cull hidden faces *only inside the same rigid group* if the mesh will be rigged.
3. **Limb solvers:**
   - One-piece limbs: aim + shoulder slide (`_sx/_sy/_sz`), or runtime-cut at the elbow (`split`) **without modifying the source model** when a gesture needs bending.
   - Two-piece limbs: 2-bone IK with explicit `elbow` + `pole` vector for reach/contact gestures.
4. **Chains:** tails, necks, wing tips, and streamers run as lagged copies of a driver channel.
5. **Default clip set:** `idle` + 2 idle variations + `walk` (grounded in a real reference animal's gait, e.g., knuckle-walk, S-curve lizard spine, grazing trot).

## Craft Rules (Common Failure Fixes)
- **Wings:** bend at `shoulder -> elbow -> wrist`; **downstroke faster than recovery**; tips lag behind. Never rotate a wing as one stiff plank.
- **Seamless idle chaining:** every `idle` starts and ends on the **exact shared rest pose with zero velocity**, so idles chain in any order with no snap.
- **Lagged chain seam rule:** finish driver keys `lag × segments` frames early so trailing segments settle cleanly on the loop boundary — otherwise seams tear open!
- **Repeated features (multi-heads, streamers):** stagger phase/timing independently and give visible range (e.g. heads turning up to ~30°).
- **Contact gestures:** measure exact distance/height numerically via probe script rather than guessing from viewport renders.

## Check → Render → Export Pipeline
1. **Fast gate check first:** render 2–4 keyframes per clip (3/4 + side) and print **seam, rest-pose, and floor-clearance** results. Fix every **FAIL** before full render.
2. **Full preview:** render 30 fps preview clips (half-speed check + idle chain + side walk view).
3. **Export:** single GLB/FBX containing all named clips; reopen to verify joint names, clip count, and non-zero keyframe curves.

## Headless Flags
```bash
blender -b --factory-startup --python anim_build.py -- --mode check
blender -b --factory-startup --python anim_build.py -- --mode full
```
Keep CPU/memory bounded on low-RAM hosts; inspect **side walk** and **rest-pose seam** before approving.
