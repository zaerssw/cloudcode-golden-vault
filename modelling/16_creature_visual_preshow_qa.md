# Creature Visual Pre-Show QA

## When to Use
Mandatory multi-angle review gate **before showing or approving** any Roblox/Blender/3D Studio creature, pet, boss, or stylized hero model. Passing structural checks confirms soundness — visual approval still requires inspecting renders.

## Required Angles
Capture **all 4 angles** (never judge from front 3/4 alone):
1. **Front** (symmetry, eye visibility, stance width)
2. **Side** (head profile steps, limb zigzag bend, grounded feet)
3. **Back** (fur/feather/plate coverage, zero bare core, tail root)
4. **3/4 Back** (wing back-faces, hidden gaps, seam penetration)

## Pass / Fail Gate Checklist
- [ ] **Side matches front quality:** nose → muzzle → brow → forehead profile reads clearly.
- [ ] **Head solids & eyes:** distinct toned solids; eyes recessed in dark sockets, **≤ 15% occluded** from any angle; both eyes visible from front; dark pupil seated flush (no floating).
- [ ] **Jaw & teeth:** slim, tapered, closed under muzzle in rest pose; fangs rooted with zero clipping.
- [ ] **Origins:** mane, horns, antlers, wings, ears, and tail grow strictly from anatomical roots.
- [ ] **Coverage:** uneven, rooted fur/feather/plate tiers cover all views including back — **zero bare core patches**.
- [ ] **Limbs & grounding:** thick zigzag ridged legs (not straight posts), compact paws, every limb sinks into torso and overlaps at every joint, bottom feet flat on `Y=0`.
- [ ] **Bulk & ornaments:** torso matches target bulk; ornaments preserve count, thickness, tilt, and seating.
- [ ] **Materials & shading:** flat crisp shading per part, cohesive sampled tones, glow recessed and restrained; studs (if requested) clearly visible on light parts.
- [ ] **Clean interior:** zero floating parts, zero see-through seam gaps, zero slabs poking through host torso.
- [ ] **Tri budget:** ≤ 7,000 tris after hidden-face culling inside rigid groups (trim if > 7,700 before culling).
- [ ] **Export verified:** reopen exported `.glb` / model and confirm part names, scale, and materials survived intact.

## Repair Rule
**Never list a failing gate as a "known issue."** Fix it in place, re-render the affected angle(s), and re-check before presenting. Compare close-ups beside the brief/reference on every round.
