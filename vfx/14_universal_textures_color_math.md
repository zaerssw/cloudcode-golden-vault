# Universal Textures, HSV Ramps & Transparency Math

Pair verified built-in textures with HSV shifts and `NumberSequence` envelopes for any element. **Never invent `rbxassetid://` digits.**

## Verified Textures (`rbxasset://textures/particles/`)
Use only these `.dds` files (or `""`): `forcefield_vortex_main.dds`, `forcefield_glow_main.dds`, `explosion01_shockwave_main.dds`, `explosion01_implosion_main.dds`, `explosion01_core_main.dds`, `fire_main.dds`, `fire_sparks_main.dds`, `smoke_main.dds`, `sparkles_main.dds`.

## Element Pairing Table (`0.0 -> 0.45 -> 1.0`)
Prefix textures with `rbxasset://textures/particles/`. `LE`=`LightEmission`, `LI`=`LightInfluence`. Shift Hue 10-30° toward cool/dark, raise S, lower V (Void inverts).

| Element | Primary | Secondary | Ramp (0 -> 0.5 -> 1) | LE/LI |
|---|---|---|---|---|
| **Fire** | `fire_main` | `fire_sparks_main` | `#FFF6C2->#FF7A18->#5E140B` | `0.85/0.1` |
| **Frost** | `smoke_main` | `sparkles_main` | `#F0FDFF->#5CD1FF->#1C4E8A` | `0.65/0.3` |
| **Lightning** | `forcefield_glow_main` | `fire_sparks_main` | `#FFFFFF->#7CE8FF->#2952FF` | `1.0/0.0` |
| **Void** | `forcefield_vortex_main` | `explosion01_implosion_main` | `#0F041F->#6A1B9A->#D580FF` | `0.4/0.2` |
| **Holy** | `forcefield_glow_main` | `sparkles_main` | `#FFFFFF->#FFE27A->#B8860B` | `0.95/0.0` |
| **Arcane** | `forcefield_vortex_main` | `sparkles_main` | `#E8D7FF->#8C52FF->#2A135E` | `0.9/0.05` |
| **Nature** | `smoke_main` | `sparkles_main` | `#DDF58C->#4CAF50->#1B4332` | `0.35/0.6` |
| **Wind** | `forcefield_vortex_main` | `explosion01_shockwave_main` | `#FFFFFF->#C8E6EC->#708D96` | `0.25/0.7` |
| **Blood/Slash** | `forcefield_vortex_main` | `fire_sparks_main` | `#FFB3B3->#C61A1A->#2E0404` | `0.45/0.4` |
| **Cyber/Sci-Fi** | `explosion01_shockwave_main` | `forcefield_glow_main` | `#E6FFFF->#00F0FF->#0052FF` | `1.0/0.0` |

## Light, ZOffset & Envelope Rules
- Avoid `LE=1` + `LI=1` (washes flat gray in sun). Energy: `LE 0.8-1.0, LI 0-0.1, Brightness 2-4`. Smoke/dust/nature: `LE 0-0.35, LI 0.6-1.0`.
- Bright sky contrast: add a dark `smoke_main.dds` backdrop (`LE 0, LI 0.8, ZOffset -0.5`) behind glow layers.
- `ZOffset`: ground `-1..-0.5`, backing `-0.2..0`, hero `0.2..1`, core `1.2..2`, sparks `2..3`.
- Also usable: `explosion01_core_main.dds` (dense blast body) or `""` (crisp dots).

```lua
local function makeEnvelope(peakAlpha: number, peakT: number, holdEndT: number): NumberSequence
    local pT = math.clamp(peakT, 0.05, 0.45)
    local hT = math.clamp(holdEndT, pT + 0.05, 0.9)
    local e = math.clamp(1 - peakAlpha, 0, 1)
    return NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(pT, e),
        NumberSequenceKeypoint.new(hT, math.min(1, e + 0.25)),
        NumberSequenceKeypoint.new(1, 1),
    })
end

local function makeRamp(c0: Color3, c1: Color3, c2: Color3): ColorSequence
    return ColorSequence.new({
        ColorSequenceKeypoint.new(0, c0),
        ColorSequenceKeypoint.new(0.45, c1),
        ColorSequenceKeypoint.new(1, c2),
    })
end
```
