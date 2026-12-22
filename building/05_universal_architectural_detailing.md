# Architectural Detailing (Anti-Blockout Rules)

Never emit bare flat boxes! Apply **depth, overhang, rhythm, and grounding** on every building, shrine, tower, or sci-fi structure using native `Part` / `WedgePart` / `CornerWedgePart` via `HelperKit`.

## High-Impact Geometry Tricks (DevForum / Creator Docs)
- **True Scale Floors (R15 = `5` studs tall)**: Wall height **`>= 10–14` studs**, doorways **`>= 5×8` studs**, beams span left-to-right along **`X`** (curved eaves arc upward in **`+Y`**, **NEVER** `sin/cos` along `Z`!). Never chain child CFrames off `uprightCylinder` (`90°` rotated)!
- **Recessed-plane trick (72% fewer parts)**: One continuous `Glass` sheet *thinner* than the outer wall spanning all window bays + proud horizontal/vertical frame strips. Creates crisp recessed shadows without 200 tiny bricks.
- **Overhanging eaves & curved roofs**: Extend roofs **`1–2` studs** past walls (`+1` stud fascia lip). For **Asian/Torii sweeping roofs**: start at `30°` ridge pitch, chain `WedgePart` segments rotating **`3°` per step** upward/outward into flared eaves.
- **Wall breakup**: Extrude **corner pilasters** `0.3–0.6` studs proud of walls; run continuous **baseboards** (bottom) and **cornice bands** (between floors & roofline).
- **3D 9-slice modular kit (`fuandy51`)**: Split tall structures into `bot` (stepped foundation + doorway), `top` (repeated mid floors), `cap` (battlement/cornice), `roof` (hip/gable `WedgePart` + `CornerWedgePart` caps).
- **Medieval / Gothic**: Stepped plinth, buttress pillars, vertical slit windows (dark recessed interior), crenellated parapet merlons (`2×2×1`), overhanging corner turrets.
- **Sci-Fi / Cyber**: Monochrome `Metal`/`SmoothPlastic` hull + thin `Neon` edge strips (tamed!) + `0.25`-stud angled structural struts supporting roof overhangs + recessed tinted `Glass` bay.
- **PBR note**: `MaterialVariant` uses `MaterialPattern.Organic` to break tiling; `SurfaceAppearance` requires **OpenGL (`Y+`)** normal maps, binary `Metalness` (`0` or `1`).

## Canonical Grounding & Roof Helper (`HelperKit`)
```lua
--!strict
local HK = require(game:GetService("ReplicatedStorage"):WaitForChild("HelperKit"))

local function addOverhangRoof(parent: Instance, center: Vector3, spanX: number, spanZ: number, rise: number, col: Color3, mat: Enum.Material)
    local halfZ = spanZ * 0.5 + 1.5 -- 1.5 stud eave overhang
    for _, s in { -1, 1 } do
        HK.wedge({
            Parent = parent, Name = "Roof_" .. s,
            Size = Vector3.new(spanX + 3, rise, halfZ),
            CFrame = CFrame.new(center + Vector3.new(0, rise * 0.5, s * halfZ * 0.5)) * CFrame.Angles(0, if s > 0 then math.pi else 0, 0),
            Color = col, Material = mat, CastShadow = true,
        })
    end
end
-- Always finish with: HK.groundModel(model, floorY) (world-space minY + PivotTo; safe if PrimaryPart==nil or rotated cylinders; NEVER SetPrimaryPartCFrame!)
```
*2-pass rule: (1) Build stepped foundation + pilasters + recessed walls + doors/windows + overhanging roof -> (2) Capture viewport with Gemini Vision -> fix any floating/bare wall.*
