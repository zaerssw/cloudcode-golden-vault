# Faceted Creature Anatomy (Multi-Solid)

## When to Use
Bosses, pets, mounts, winged/quadruped creatures in Roblox or Blender/3D Studio. Build each readable form as a **closed flat-shaded solid with its own tone** — never one blobby lofted skin.

## Head (Back to Front)
1. Skull with recessed eye pockets, then nose bridge and forehead plate.
2. Slanted brow with a dark brow-shadow strip, then seated eye (dark pupil piece flush on eye; eyes keep their own color, never body glow).
3. Cheek block/ridge, muzzle with stepped pads, nose, thin closed mouth line.
4. Slim tapered jaw closed under the muzzle (rest pose closed; no cavity/tongue), ears with seated inner ear.
- **Eye visibility:** deep-set, never proud; at most **15% hidden** from any view (narrow bridge / push eyes slightly out if occluded).
- **Side profile:** must read as cleanly as front view (clear nose → muzzle → brow → forehead steps).

## Torso & Limb Load Path
- Separate chest, waist, and hip masses; torso bulk matches reference.
- Map load path in side & front views as shared constants before building:
  `hip/shoulder -> upper -> knee/elbow -> lower -> ankle/wrist -> paw/hoof/talon`.
- **Every segment tapers distinctly** with visible direction/width change at joints; feet grow cleanly out of the lower leg (no stuck-on shoe blocks).
- **Connect through the body:** limb roots sink inside torso volume so shoulders/hips read as one sloping mass (zero floating limbs beside body).
- Thick zigzag ridged legs beat straight posts; keep paws compact.
- Ornaments, horns, mane, and tail grow strictly from anatomical origins (skull/rump/shoulders) — never poke through the host as slabs.

## Wings & Feathers
- **Fanned individual blades:** short coverts over long primaries, each tapered with a center ridge, rooted on arm/wrist (never parallel slats or flat planks).
- **Diamond cross-section:** thickest along arm/shoulder, thinning toward trailing edge and tips.
- Build layers on **both faces** (coverts, secondaries, primaries) so wings read cleanly from behind.
- Leading edge is clad in coverts or tapered faceted bone.

## Content & Taste
- Closed mouth (teeth may peek); no scars/slashes/blood for all-ages games (glowing runes/seams OK).
- Glow only where requested, **recessed in dark pockets**, never raised.
- No held props in claws unless explicitly requested; creatures stand on their legs.
- Flat shading, sharp crisp edges, **budget ≤ 7,000 tris** after hidden-face removal inside rigid groups.
