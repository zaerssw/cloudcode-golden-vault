# Lighting Preset: Night Cyber

Deep indigo shadow base with sharp cyan/magenta rim separation. Restraint on `BloomEffect` keeps neon readable and avoids blinding purple smear.

## Exact `Lighting` Properties
```lua
--!strict
local Lighting = game:GetService("Lighting")
Lighting.LightingStyle = Enum.LightingStyle.Realistic -- replaces deprecated Lighting.Technology
Lighting.PrioritizeLightingQuality = true -- enables crisp local neon reflections & ShadowSoftness
Lighting.GlobalShadows = true
Lighting.ClockTime = 0.6 -- deep night
Lighting.GeographicLatitude = 20
Lighting.Brightness = 0.65
Lighting.ExposureCompensation = 0.15
Lighting.ShadowSoftness = 0.18
Lighting.EnvironmentDiffuseScale = 0.35
Lighting.EnvironmentSpecularScale = 1.0 -- wet metal/asphalt pop
Lighting.Ambient = Color3.fromRGB(24, 28, 56) -- deep indigo shadow floor
Lighting.OutdoorAmbient = Color3.fromRGB(36, 44, 82)
Lighting.ColorShift_Top = Color3.fromRGB(78, 128, 255)
Lighting.ColorShift_Bottom = Color3.fromRGB(48, 18, 62)
```

## Post-Processing Stack (Parent to `Lighting`)
| Instance | Key Properties | Exact Values |
|---|---|---|
| `Atmosphere` | `Density` / `Offset` | `0.42` / `0.10` |
| `Atmosphere` | `Color` / `Decay` | `RGB(26, 36, 74)` / `RGB(128, 38, 118)` |
| `Atmosphere` | `Glare` / `Haze` | `0.15` / `2.2` |
| `BloomEffect` | `Intensity` / `Size` / `Threshold` | `0.48` / `24` / `1.05` |
| `ColorCorrectionEffect` | `Brightness` / `Contrast` / `Saturation` | `0.00` / `0.16` / `0.18` |
| `ColorCorrectionEffect` | `TintColor` | `RGB(224, 234, 255)` |

Remove or disable `SunRaysEffect` (`Enabled = false`) at night.

## Cyan / Magenta Rim Contrast Strategy
- **60% cool shadow zones**: Keep walls/floors dark desaturated blue-grey (`RGB(30, 34, 46)`, `Concrete`/`Basalt`).
- **Key accent pools**: Alternate **cyan** (`RGB(42, 224, 255)`) street lights and **magenta** (`RGB(245, 58, 172)`) signage on opposite sides of streets/alleys so every character wears dual rim lights.
- **Controlled `PointLight` / `SurfaceLight`**:
  - Street/neon trim: `Brightness = 1.4–2.2`, `Range = 18–26`, `Shadows = false` (except 2–4 hero lights).
  - Never crank `Brightness > 4` on close walls; dark alleys turn blown-out white.
- **Thin Neon strips**: Use `0.08–0.18` stud strips rather than giant neon blocks so silhouettes stay sharp.

## Readability Guardrails
- Check an unlit R15 avatar in the darkest corner: if completely black, nudge `Ambient` up slightly to `RGB(34, 40, 74)` rather than adding spam lights.
- Keep `BloomEffect.Threshold >= 0.95` and `Intensity <= 0.6` so signage text stays legible.
