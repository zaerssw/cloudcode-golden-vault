# Roblox API Guardrails (2026 Verified)

Use this lookup table to eliminate the most common AI-generated Roblox API hallucinations. Every entry in the right column is verified Studio Luau.

## Hallucination vs Real API Table
| Common AI Hallucination (DO NOT USE) | Verified Roblox API |
|---|---|
| `trail.Width0` / `trail.Width1` | `trail.WidthScale = NumberSequence.new(1, 0)` (or `HelperKit.trail`) |
| `Enum.ParticleEmitterOrientation` | `pe.Orientation = Enum.ParticleOrientation.FacingCamera` |
| `pe.EmissionRate = 20` | `pe.Rate = 20` |
| `Enum.PartType.Sphere` | `Enum.PartType.Ball` |
| `Instance.new("Cylinder")` / `"CylinderPart"` / `"Ball"` | `Instance.new("Part")` then `p.Shape = Enum.PartType.Cylinder` or `.Ball` |
| `Instance.new("Part", parent, extraArg)` (3+ args) | `local p = Instance.new("Part")` then assign props, then `p.Parent = parent` |
| `Enum.Material.Gold` / `.Obsidian` / `.Paper` | `Enum.Material.Metal` / `.Basalt` / `.Fabric` (tinted with `.Color`) |
| `cylinderMesh.Radius = 2` | `CylinderMesh` has NO `Radius`; use `Scale` or `Part` (`Enum.PartType.Cylinder`) |
| `part.TextureID = ...` | Base `Part` has NO `TextureID`; use child `Decal`/`Texture` (or `MeshPart.TextureID`) |
| `pointLight.Position = ...` / `sound.Position = ...` | Parent `PointLight`/`Sound` to a `BasePart` or `Attachment` inside one |
| Fake `rbxassetid://<ID>` guessed numbers | Omit or leave `""` unless asset ID is verified in Studio/Toolbox |
| Solid opaque `Neon` cylinder for aura/shockwave | Translucent layered `ParticleEmitter`/`Beam`/`Glass` or thin high-transparency rim |

## Cylinder Local-X Axis Trap
In Roblox, `Enum.PartType.Cylinder` stretches along its **local X axis** (`Size = Vector3.new(length, diameter, diameter)`), **not** Y!
To stand a cylinder upright at `bottomPos`, rotate `90°` around Z or call `HelperKit.uprightCylinder(parent, bottomPos, radius, height, color, material, transparency)`.

## `TweenInfo.new` Argument Order
Exact parameter order (all except `time` optional):
```lua
TweenInfo.new(
	0.35,                         -- time (seconds)
	Enum.EasingStyle.Quad,        -- easingStyle
	Enum.EasingDirection.Out,     -- easingDirection
	0,                            -- repeatCount (-1 = infinite)
	false,                        -- reverses
	0                             -- delayTime (seconds)
)
```
Or use `HelperKit.tween(inst, duration, style, dir, goal, repeatCount, reverses)`.

## `Vector3` Formatting (No `%v`)
Luau `string.format` has no `%v` specifier. Use `tostring(v)` or explicit floats:
```lua
--!strict
local v = Vector3.new(1.25, 4, -3.5)
print(string.format("(%.2f, %.2f, %.2f)", v.X, v.Y, v.Z))
print(tostring(v))
```
Also pass `ColorSequence`, `NumberSequence`, and `NumberRange` types accurately—`HelperKit.emitter` and `HelperKit.trail` safely coerce colors/numbers/tables into these types.
