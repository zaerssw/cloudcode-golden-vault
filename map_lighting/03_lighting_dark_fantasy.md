# Lighting Preset: Dark Fantasy

Moody desaturated slate shadows carved open by warm amber torchlight. Dark does **not** mean pitch-black—player silhouettes and doorways must remain legible at 40 studs.

## Exact `Lighting` Properties
```lua
--!strict
local Lighting = game:GetService("Lighting")
Lighting.LightingStyle = Enum.LightingStyle.Realistic -- replaces deprecated Lighting.Technology
Lighting.PrioritizeLightingQuality = true -- ShadowSoftness applies in Realistic
Lighting.GlobalShadows = true
Lighting.ClockTime = 20.4 -- blue-hour twilight / moonlit gloom
Lighting.GeographicLatitude = 48
Lighting.Brightness = 0.85
Lighting.ExposureCompensation = 0.05
Lighting.ShadowSoftness = 0.45 -- soft overcast feel
Lighting.EnvironmentDiffuseScale = 0.45
Lighting.EnvironmentSpecularScale = 0.40
Lighting.Ambient = Color3.fromRGB(36, 44, 62) -- readable cool slate shadow
Lighting.OutdoorAmbient = Color3.fromRGB(52, 62, 86)
Lighting.ColorShift_Top = Color3.fromRGB(118, 138, 178)
Lighting.ColorShift_Bottom = Color3.fromRGB(28, 30, 42)
```

## Post-Processing Stack (Parent to `Lighting`)
| Instance | Key Properties | Exact Values |
|---|---|---|
| `Atmosphere` | `Density` / `Offset` | `0.38` / `0.18` |
| `Atmosphere` | `Color` / `Decay` | `RGB(66, 76, 98)` / `RGB(98, 72, 64)` |
| `Atmosphere` | `Glare` / `Haze` | `0.22` / `2.4` |
| `BloomEffect` | `Intensity` / `Size` / `Threshold` | `0.36` / `22` / `1.15` |
| `ColorCorrectionEffect` | `Brightness` / `Contrast` / `Saturation` | `-0.02` / `0.14` / `-0.08` |
| `ColorCorrectionEffect` | `TintColor` | `RGB(238, 232, 224)` |

Optional soft `SunRaysEffect`: `Intensity = 0.05`, `Spread = 0.85` if moonlight shafting is visible.

## Warm Torchlight vs Cool Shadow Contrast
- **Moon / sky fill**: Cool slate blue (`RGB(52, 62, 86)`) lifts unlit stone roofs and silhouettes.
- **Torches, braziers, lanterns**: Warm amber-orange (`Color3.fromRGB(255, 168, 76)`), `PointLight` with `Range = 16–24`, `Brightness = 1.8–2.6`, `Shadows = true` only on hero room braziers.
- **Subtle flame flicker** (optional local script): oscillate `Brightness` by `±0.25` using `math.sin(t * 7.3) * 0.14 + math.cos(t * 13.1) * 0.11`. Never strobe harshly.
- **Focal accent**: Use one rare cool-magic color (pale teal `RGB(92, 210, 200)` or violet `RGB(168, 92, 255)`) ONLY on the boss altar or objective portal so it contrasts against orange torches!

## Silhouette Readability Checklist
- [ ] Darkest stone walls stay `>= RGB(42, 46, 54)` (avoid pure black).
- [ ] Warm lights mark **navigable paths & doors**; cool haze marks **background depth**.
- [ ] No overlapping high-brightness torches clipping stone to flat white.
- [ ] R15 character rim remains visible against distant walls without flashlight needed.
