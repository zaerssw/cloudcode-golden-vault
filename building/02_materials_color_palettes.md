# Materials & Color Palettes (60-30-10 Rule)

Only use real Roblox `Enum.Material` values! Never invent material names (`Gold`, `Obsidian`, `Paper`, `Steel`, `Stone` do **not** exist in Roblox).

## Verified `Enum.Material` Combos
| Look Desired | Real `Enum.Material` | Suggested Color Range |
|---|---|---|
| Gold / Brass trim | `Metal` | `RGB(205, 168, 78)`–`(225, 188, 96)` |
| Obsidian / Dark crystal | `Basalt` or `Glass` | `RGB(28, 26, 38)`–`(44, 42, 58)` |
| Paper / Parchment / Banner | `Fabric` or `SmoothPlastic` | `RGB(224, 210, 182)` |
| Cut stone / Castle wall | `Slate`, `Granite`, `Concrete` | `RGB(78, 84, 96)`–`(142, 140, 134)` |
| Warm masonry | `Brick` | `RGB(132, 78, 66)` |
| Structural timber | `Wood`, `WoodPlanks` | `RGB(88, 62, 44)`–`(138, 102, 72)` |
| Windows / Energy shields | `Glass` (`Transparency 0.35–0.7`) | tinted light blue/amber |
| Subtle rune / lamp glow | `Neon` (tiny area only!) | high sat, small thickness |

Pair **matte** (`Slate`, `Concrete`, `Fabric`, `Wood`) against **specular** (`Metal`, `Glass`) for instant material readability.

## The 60–30–10 Color Rule
- **60% Dominant (calm, desaturated)**: Floors, main walls, terrain base. Keep saturation low (`10–25%`) so gameplay pops.
- **30% Secondary (mid-contrast)**: Pillars, roofs, beams, crates, trim bands. Supports the dominant tone.
- **10% Accent (vibrant, focal)**: Banners, portals, gems, lanterns, interactive levers. High saturation (`60–90%`), limited area!

Never paint an entire building in pure `RGB(255, 255, 255)` or `RGB(0, 0, 0)`—clamp neutrals to **`RGB(22, 24, 30)`** min and **`RGB(228, 226, 220)`** max so lighting retains shadow/highlight depth.

## 4 Curated Theme Palettes
1. **Sunlit Citadel (Golden Fantasy)**
   - 60%: Limestone walls `RGB(206, 198, 182)` (`Concrete`/`Granite`)
   - 30%: Warm slate roof/trim `RGB(72, 86, 108)` (`Slate`) + Oak `RGB(118, 84, 56)` (`Wood`)
   - 10%: Royal banner & brass `RGB(210, 168, 72)` (`Metal`) / `RGB(42, 128, 196)` (`Fabric`)
2. **Cyber Neon Alley (Sci-Fi Night)**
   - 60%: Wet asphalt/walls `RGB(34, 38, 48)` (`Concrete`/`Basalt`)
   - 30%: Industrial panels `RGB(66, 74, 90)` (`Metal`) + tinted `Glass`
   - 10%: Cyan `RGB(48, 224, 245)` + Magenta `RGB(235, 68, 168)` (`Neon` strips only)
3. **Ashen Keep (Dark Fantasy)**
   - 60%: Cold masonry `RGB(54, 58, 68)` (`Slate`/`Basalt`)
   - 30%: Aged timber `RGB(76, 56, 44)` (`Wood`) + iron `RGB(42, 46, 52)` (`Metal`)
   - 10%: Torch ember `RGB(255, 162, 68)` (`Neon` core + `PointLight`)
4. **Cozy Harbor Town (Stylized Day)**
   - 60%: Warm plaster `RGB(222, 210, 188)` (`SmoothPlastic`/`Concrete`)
   - 30%: Terracotta brick `RGB(168, 92, 68)` (`Brick`) + cedar `RGB(128, 88, 58)` (`WoodPlanks`)
   - 10%: Teal awnings/shutters `RGB(58, 148, 152)` (`Fabric`/`Wood`)
