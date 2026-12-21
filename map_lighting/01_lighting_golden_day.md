# Lighting Preset: Golden Stylized Day

Warm late-afternoon sun (`ClockTime = 15.8`) produces long sculpting shadows, rich gold highlights, and cool blue shadow fill so models look dimensional instead of washed out.

## Exact `Lighting` Properties
```lua
--!strict
local Lighting = game:GetService("Lighting")
Lighting.LightingStyle = Enum.LightingStyle.Soft -- or Realistic (ShadowSoftness applies in Realistic)
Lighting.PrioritizeLightingQuality = true -- replaces deprecated Lighting.Technology
Lighting.GlobalShadows = true
Lighting.ClockTime = 15.8 -- crisp low-angle golden sun
Lighting.GeographicLatitude = 32
Lighting.Brightness = 2.6
Lighting.ExposureCompensation = 0.08
Lighting.ShadowSoftness = 0.25
Lighting.EnvironmentDiffuseScale = 0.85
Lighting.EnvironmentSpecularScale = 0.65
Lighting.Ambient = Color3.fromRGB(78, 88, 114) -- cool sky fill in shadows
Lighting.OutdoorAmbient = Color3.fromRGB(118, 128, 152)
Lighting.ColorShift_Top = Color3.fromRGB(255, 224, 178)
Lighting.ColorShift_Bottom = Color3.fromRGB(84, 96, 126)
```

## Post-Processing Stack (Parent to `Lighting`)
Clear existing duplicates by name before creating new instances:

| Instance | Key Properties | Exact Values |
|---|---|---|
| `Atmosphere` | `Density` / `Offset` | `0.28` / `0.25` |
| `Atmosphere` | `Color` / `Decay` | `RGB(214, 224, 240)` / `RGB(255, 198, 138)` |
| `Atmosphere` | `Glare` / `Haze` | `0.35` / `1.4` |
| `BloomEffect` | `Intensity` / `Size` / `Threshold` | `0.32` / `20` / `1.35` |
| `ColorCorrectionEffect` | `Brightness` / `Contrast` / `Saturation` | `0.02` / `0.10` / `0.14` |
| `ColorCorrectionEffect` | `TintColor` | `RGB(255, 246, 232)` |
| `SunRaysEffect` | `Intensity` / `Spread` | `0.10` / `0.65` |

## Setup Helper Snippet
```lua
--!strict
local function ensure(parent: Instance, className: string, name: string): Instance
	local existing = parent:FindFirstChild(name)
	if existing and existing.ClassName == className then
		return existing
	end
	if existing then existing:Destroy() end
	local inst = Instance.new(className)
	inst.Name = name
	inst.Parent = parent
	return inst
end
```
Create `"GoldenAtmosphere"`, `"GoldenBloom"`, `"GoldenCC"`, `"GoldenSunRays"` with `ensure(...)`, then assign properties from the table above.

## Tuning Tips & Guardrails
- **`Lighting.Technology` is DEPRECATED**: use `LightingStyle` (`Soft`/`Realistic`) + `PrioritizeLightingQuality`; optional `LightAttenuationMode = Realistic` & `ColorGradingEffect.TonemapperPreset`.
- **Shadow readability**: Never raise `Ambient` above `RGB(130,130,130)` or sunlit faces flatten out.
- **Keep Bloom crisp**: Threshold `>= 1.25` ensures only sky highlights, water glints, and `Neon` accents glow—white walls should **not** bloom.
- **Golden hour shift**: Slide `ClockTime` between `14.5` (bright energetic day) and `17.1` (dramatic amber sunset; raise `Glare` to `0.55`).
- Avoid pairing legacy `FogStart`/`FogEnd` with `Atmosphere`; `Atmosphere` overrides legacy fog cleanly.
