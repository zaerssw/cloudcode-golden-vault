# Universal Flipbooks, Caps & Client Optimization

Keep combat and ultimates at 60 FPS on desktop and mobile by honoring particle caps, flipbook padding, `Highlight` slots, and client-side replication.

## Hard Engine Caps
| Rule | Limit / Value | Guardrail |
|---|---|---|
| `Rate` | `<= 400/s` desktop, `<= 100/s` mobile | Scale by `TouchEnabled` / quality |
| `Lifetime` | `<= 20s` hard cap | Combat: `0.15-2.5s` |
| `FlipbookFramerate` | `<= 30 FPS` | Match `Duration = frames / fps` |
| `SpreadAngle` | `Vector2.new(x, y)` | Replaces deprecated `VelocitySpread` |
| `Highlight` | **255 active client cap** | `Enabled=false` holds a slot—**destroy**! |
| Active particles | `<= 45` hit, `<= 120` ult | Protects mobile GPU fill-rate |
| `PointLight` | `<= 1` / FX, `Shadows=false` | `Range <= 28`; tween brightness out |

## Flipbook Layout & Padding
`Enum.ParticleFlipbookLayout`:
- `Grid2x2` (4 frames, 512px -> 256px cell): subtle puffs/flicker.
- `Grid4x4` (16 frames, 1024px -> 256px cell): fire, blasts, hits.
- `Grid8x8` (64 frames, 1024px -> 128px cell): cinematic loops.
- **Padding**: Keep **4-8 px transparent margin** per cell edge to avoid mipmap seams. Use `FlipbookMode.OneShot` (bursts), `Loop` (fire/auras), or `PingPong` (orbs). Avoid `Squash` on rigid sheets.

## Replication, Culling & Pooling
- **Client-only VFX**: Server validates hit, fires `RemoteEvent:FireAllClients(fxName, cf, scale)` (use `UnreliableRemoteEvent` for cosmetic spark/step spam).
- **Distance cull**: Skip minor FX past `140` studs (mobile `85`), ults past `280` studs.
- **Cleanup & pooling**: Always call `HelperKit.cleanup(root, maxLife + 0.5)` (`Debris`). For >10 hits/s, pool anchored `Part`+`Attachment` containers.

## Highlight Slot Manager (255-Safe)
```lua
local Debris = game:GetService("Debris")
local MAX_HIGHLIGHTS = 220
local active: { Highlight } = {}

local function flashHighlight(target: Model, color: Color3, duration: number): Highlight
    for i = #active, 1, -1 do
        if not active[i].Parent then
            table.remove(active, i)
        end
    end
    if #active >= MAX_HIGHLIGHTS then
        local old = table.remove(active, 1)
        if old then old:Destroy() end
    end
    local h = Instance.new("Highlight")
    h.Adornee = target
    h.FillColor = color
    h.FillTransparency = 0.55
    h.OutlineColor = Color3.new(1, 1, 1)
    h.DepthMode = Enum.HighlightDepthMode.Occluded
    h.Parent = target
    table.insert(active, h)
    Debris:AddItem(h, math.clamp(duration, 0.05, 4))
    return h
end
```
