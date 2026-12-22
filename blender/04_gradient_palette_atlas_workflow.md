# Gradient Palette Atlas Workflow (Stylized Low-Poly)

Shade an entire Blender→Roblox world kit with **one tiny texture** instead of painting every mesh (CC BY 4.0, adapted from LihFolk V2). Ideal for mobile, Synty-style packs, and untextured stylized games.

## 1. Why Gradient Strips Beat Flat Swatches
- **Top-lit baked value:** Darker base, lighter crown — survives every sky/lighting level, even lowest mobile graphics.
- **Ground contact:** Bottom `10%–20%` darkens toward ground tone, seating rocks/walls without AO.
- **Hue shifting:** Shift shadows toward cool blue/purple and highlights toward warm yellow (single biggest leap from "programmer art" to stylized art).
- **Foliage depth:** Inner leaf blobs sample darker half, outer clusters sample lighter half.

## 2. Atlas Sizes & Strip Widths
Pick **one** strip direction for the whole image (vertical, dark at bottom, is standard):
| Atlas | Strips | Strip Width | Best For |
|---|---:|---|---|
| `64×64` | `8` | `8 px` | Single prop family / prototype |
| `128×128` | `16` | `8 px` | One zone kit (`< 40` studs view) |
| `256×256` | `16` | `16 px` | Full game palette, **distant scenery safe** |
| `512×256` | `32` | `16 px` | Large mobile-safe palette |

**Rule:** `8 px` minimum for close props; **`16 px`** for distant cliffs, trees, and skyline buildings (survives mip levels `1–3` without bleeding neighbor strips).

## 3. Inside Every Strip
- **Bottom `15%`:** Contact shadow (zone shadow hue).
- **Middle `70%`:** Smooth body ramp (`~3` value steps; keep total HSV value spread **`<= 40`** to avoid striped banding).
- **Top `15%`:** Highlight (lighter, warmer/cooler, slightly lower saturation).
- **Special strips:** Flat solid accents (gold/eyes/gems/UI match), two-hue ramps (sunset/water), neutral grey ramp (`TintMask`), and **`1–2` reserved empty strips** so future materials never shift existing strip indices.

## 4. Filtering, Padding & Format Traps
- **Order similar colors adjacent** (greens beside greens) so distant mip bleed shifts slightly rather than flashing a seam.
- **Padding:** Extend strip edges `1–2 px` outward; keep **all UVs >= `2 px` inside** strip edges (bilinear `2×2` sampling bleeds borders).
- **Always PNG (8-bit, sRGB, RGB-only)** — JPG blocks smear strips; skip alpha unless using `SurfaceAppearance.TintMask`.
- **UV projection in Blender (Edit Mode):**
  1. Gradient faces: `Numpad 1` -> `UV > Project from View` -> UV Editor `S X 0` (vertical line) -> scale `Y` inside `15%–95%` -> `G X` to strip center.
  2. Flat swatch faces: select -> `S 0` (point) -> move to flat strip center.
- Test props at **maximum gameplay distance** and on a mobile emulator, not just zoomed in.
