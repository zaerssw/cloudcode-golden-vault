# Modular Grid Architecture (Roblox Building)

Build every structure on an integer snap grid so walls, pillars, roofs, and props align seamlessly with zero gaps or Z-fighting.

## Master Snap Grid
- **Macro / Structural**: **8-stud** bays / **4-stud** spans (Creator Docs also standardizes **5-stud** modular kits, `15×5` divisible, max `1024×1024` trim-sheet textures—pick one grid per map and stay consistent).
- **Detail / trim grid**: **0.5 / 0.25 studs** (plinths, moldings, cornices, mullions).

## Standard Dimensions (Relative to R15 = ~5 studs tall)
| Element | Width | Height | Thickness |
|---|---|---|---|
| Interior wall | 4 / 8 / 12 | 14–16 | 1.0–1.5 |
| Exterior wall | 8 / 16 | 16–18 | 1.5–2.0 |
| Standard doorway | **5.0** | **8.0** | frame +0.4 proud |
| Grand double door | 8.0–10.0 | 10.0–12.0 | frame +0.6 proud |
| Window opening | 4.0 | 6.0 | sill at `Y + 3.0` |
| Hallway clearance | 10–14 min | 14–18 | — |
| Floor / slab | 8 × 8 | 1.0–1.5 | top flush at `floorY` |
| Stair riser / tread | 6–10 wide | 0.75–1.0 riser | 1.25–1.5 tread |

Never build 7-stud ceilings—camera zoom clips overhead! **14–18 studs** keeps third-person Roblox cameras comfortable.

## Three-Part Wall Formula (Base · Body · Crown)
Never place a raw flat slab wall. Break every wall vertically:
1. **Baseboard / Plinth (`0.0–1.8` studs)**: Darker, heavier material (`Slate`/`Granite`/`Brick`), protruding `0.15–0.25` studs past the main face.
2. **Body (`1.8–13.5` studs)**: Primary calm wall material (`Plaster`/`Concrete`/`WoodPlanks`/`Brick`).
3. **Cornice / Crown (`13.5–15.0` studs)**: Stepped outward trim (`+0.3` and `+0.5` studs) catching ceiling/sky highlights.

## Pillars, Trim Breaks & Corner Framing
- Place **structural pillars** (`2.0 × 16.0 × 2.0`, protruding `0.4` studs) at every corner and every **8 or 12 studs** along straight walls to kill repetition.
- Add **dado / chair rail** horizontal trim at `Y = 4.0` studs (`0.25` thick, `+0.15` proud) inside rooms to tie door frames and windows together.
- Frame doorways with **two jambs (`0.6` wide)** + **lintel (`+0.4` proud)** + slight **keystone** above center.

## Snapping & Grounding Rules
- Store a room's `origin` at the **floor surface center** (`Y = floorY`).
- Floor slabs sit below `floorY`: `posY = floorY - slabThickness * 0.5`.
- Walls rest on `floorY`: `posY = floorY + wallHeight * 0.5`.
- Overlap corner pillars slightly (`0.1` studs) around wall ends so light never leaks through diagonal seams.
- Set `Anchored = true` on all architecture; `CastShadow = true` on structural walls/roofs/pillars, `false` on tiny moldings.

## Modular Checklist
- [ ] Every bay width is a multiple of 4 or 8 studs.
- [ ] Doorways are at least `5 × 8` studs with framed trim.
- [ ] Ceilings are `14–18` studs high with visible beams or cornice.
- [ ] No flat wall runs longer than 16 studs without a pillar, window, or alcove break.
