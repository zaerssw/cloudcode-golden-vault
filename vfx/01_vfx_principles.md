# VFX Principles & Budgets

## When to Use
Foundation for every Roblox VFX asset. Layer translucent emitters, beams, trails, and brief highlights—never solid opaque neon shapes. Replicate VFX via `FireAllClients` / `UnreliableRemoteEvent` (never simulate heavy VFX on the server).

## Layer Stack & Defaults
1. **Wash** (`ZOffset -1..0`): ground ring/dust. 2. **Core** (`0..1`): seed/flash. 3. **Hero** (`1..2`): arc/vortex/fire. 4. **Sparks** (`2..3`): streaks/embers. 5. **Juice**: `Highlight`, 1 `PointLight`, FOV kick, shake.

| Property | Value / Cap | Notes |
| --- | --- | --- |
| `Rate` | `<=400/s` desktop, `<=100/s` mobile | Hard cap per emitter; one-shots use `0` + `:Emit(n)` |
| `Lifetime` | `<=20s` cap | Usually `0.1–2.8s` for combat |
| `SpreadAngle` | `Vector2` degrees | Replaces `VelocitySpread`; **no `EmitterSize` prop** |
| `FlipbookFramerate` | `<=30 FPS` | Hard flipbook cap |
| `Squash` | `<0` with `VelocityParallel` | Elongates sparks/droplets cleanly |
| `Orientation` | `FacingCamera` / `VelocityPerpendicular` / `VelocityParallel` | Flat rings: `VelPerp` + `Top` + tiny `Speed` |
| `LightEmission` / `Influence` | `0.0` / `0.8` smoke; `0.9` / `0.0` energy | Additive glow without neon bricks |
| `Brightness` / `Drag` | `2–4` flash; `3–8` puffs | Controlled HDR bloom & brake |

## Engine Caps & Verified Textures
- `Highlight`: **255** client cap; `Enabled = false` still consumes a slot—**destroy** unused instances!
- Active particles: **<=45** minor hit, **<=120** ult. `PointLight`: **<=1** (`Shadows = false`, `Range <= 28`).
- Use `Enum.ParticleOrientation`, `Trail.WidthScale`, `Rate`, 1-arg `Instance.new`, `HelperKit.cleanup(root, maxLife + 0.5)`.
- Parent `Sound`/`PointLight` to a `Part` or `Attachment`.
- Textures (`rbxasset://textures/particles/`): `forcefield_vortex_main.dds`, `forcefield_glow_main.dds`, `explosion01_shockwave_main.dds`, `explosion01_implosion_main.dds`, `explosion01_core_main.dds`, `fire_main.dds`, `fire_sparks_main.dds`, `smoke_main.dds`, `sparkles_main.dds`, or `""`.

## Luau Recipe
```lua
local HK = require(game:GetService("ReplicatedStorage"):WaitForChild("HelperKit"))

local function makeLayer(parent: Attachment, cfg: { [string]: any }): ParticleEmitter
    local pe = HK.emitter(parent, cfg.Texture, cfg.Color, cfg.Size, cfg.Lifetime, cfg.LightEmission or 0.9)
    pe.Transparency = cfg.Transparency or NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.15, 0.1),
        NumberSequenceKeypoint.new(1, 1),
    })
    pe.Speed = cfg.Speed or NumberRange.new(0.05, 0.2)
    pe.Rate = cfg.Rate or 0
    pe.ZOffset = cfg.ZOffset or 0
    pe.Brightness = cfg.Brightness or 2
    pe.LightInfluence = cfg.LightInfluence or 0
    pe.Orientation = cfg.Orientation or Enum.ParticleOrientation.FacingCamera
    return pe
end
```
