# Universal Level Layout & Player Flow

Build readable, fun, mobile-safe levels for ANY genre (arena, obby, dungeon, town, lobby, sci-fi base, forest) before prop dressing.

## 1. Macro Topologies
| Shape | Best For | Flow & Sightline Rule |
|---|---|---|
| **Hub & Spoke** | Lobbies, towns | Plaza radiates 3–5 wings; landmark visible from each |
| **Horseshoe** | Boss fights, vistas | Curved rim frames hero stage; entry faces focal wall |
| **Circular Loop** | PvP, racing | Perimeter + mid shortcut eliminates dead-ends |
| **Figure-8** | Wave/chase arenas | Two loops share a contested center bridge |
| **Vertical Tiers** | Dungeons, obbies | Upper ledges overlook lower paths; goal stays visible |

## 2. Landmarks, Leading Lines & Framing
- **Focal landmark**: `3–6×` taller than surrounds, visible within `15°` of spawn camera.
- **Leading lines**: Paths, curbs, cables, and lamps converge toward objectives.
- **Framing arches**: Closer/darker foreground arches frame brighter distant goals for depth.

## 3. Flow & Cover Spacing (R15 ≈ 5.0 studs, WalkSpeed 16, jump ≈ 7.2)
- **Cover height**: Low `3.5–4.0` studs (peek over); Full `6.5–8.0` studs.
- **Cover gap**: `16–28` studs (1.0–1.8s sprint between cover).
- **Lanes**: Flank `12–16`; main `14–22`; door `≥ 5×8` (combat choke `8–12`).
- **Obby jumps**: Horizontal `6–12` studs, step-up `≤ 5.5` studs.
- **Sightlines**: Arena cap `60–120` studs; spawn-to-first-POI `40–80` studs.

## 4. Spawn Sightlines & Lighting Breadcrumbs
Never spawn facing a blank wall. Frame: safe foreground, hero landmark, 2+ routes, and sky/depth parallax.
- **Contrast**: Dimmer/cooler corridors lead to warmer/brighter objectives.
- **Breadcrumbs**: Lamps/beacons every `24–32` studs. Parent `PointLight` to a `BasePart`/`Attachment`.

## 5. Q10 Mobile Optimization
- **≤ 500k triangles**, **≤ 500 drawcalls** visible per frame.
- Reuse modular kits & shared trim sheets; minimize unique materials.
- Use opaque walls for occlusion; enable `Workspace.StreamingEnabled = true` on large maps.
- Set `CastShadow = false` on small clutter/trim/foliage; `CanQuery/CanTouch = false` on non-interactive parts.

## 6. Breadcrumb Path Helper
```lua
--!strict
local HelperKit = require(game:GetService("ReplicatedStorage"):WaitForChild("HelperKit"))

local function addBreadcrumb(parent: Instance, groundPos: Vector3, glow: Color3)
	HelperKit.uprightCylinder(parent, groundPos, 0.35, 3.2, Color3.fromRGB(58, 62, 70), Enum.Material.Metal, 0)
	local bulb = HelperKit.part({
		Parent = parent, Name = "Beacon", Shape = Enum.PartType.Ball,
		Size = Vector3.new(0.8, 0.8, 0.8), Position = groundPos + Vector3.new(0, 3.6, 0),
		Color = glow, Material = Enum.Material.Neon,
	})
	local light = Instance.new("PointLight")
	light.Color, light.Brightness, light.Range, light.Parent = glow, 1.6, 22, bulb
end

local function layBreadcrumbs(parent: Instance, a: Vector3, b: Vector3, spacing: number, glow: Color3)
	local d = b - a
	local n = math.max(1, math.floor(d.Magnitude / math.max(8, spacing)))
	for i = 0, n do
		addBreadcrumb(parent, a + d * (i / n), glow)
	end
end
```
