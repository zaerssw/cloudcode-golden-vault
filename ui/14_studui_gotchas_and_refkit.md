# StudUI Gotchas, RefKit & Standalone Fallback (`archieharris0n/StudUI`)

Essential engine traps and fallback rules so every chunky simulator UI renders crisply on the **first pass** — with or without the full `StudUI` package.

## Roblox UI Gotchas (NEVER Repeat!)
1. **`UIGradient` multiplies `BackgroundColor3`**: Set `BackgroundColor3 = Color3.new(1, 1, 1)` on any object carrying a `UIGradient`, or colors turn muddy/dark.
2. **`ZIndexBehavior = Enum.ZIndexBehavior.Sibling`**: New `ScreenGui`s may default to `Global`, causing children with lower `ZIndex` than their parent to vanish. Force `Sibling`.
3. **Rotated `GuiObject` disables `ClipsDescendants`**: NEVER tilt windows or clipping cards. Use `Rotation = 0` on clipped containers.
4. **One `UIScale` per object**: Press bounce owns `"Bounce"`; `breathe`/`float` need a wrapper frame.
5. **Never idle-animate `Position` by a few pixels**: Roblox snaps GUI positions to integer pixels (stutters!). Sway `Rotation` or breathe `UIScale` instead.
6. **Never `ClearAllChildren()` without re-adding `UIGridLayout`/`UIPadding`**: Keep layout objects or destroy only `Frame` cards, or every shop card collapses into 1 stacked blob!
7. **Never store Roblox `Instance`s in weak tables (`__mode = "k"`)**: Luau drops wrappers and silently kills shines/animations.

## Extra `StudUI` Sub-Modules (Require Separately)
- **`require(StudUI.RefKit)`** (`858x575` reference window): `R.window(scr, root, title, bar, size?)`, `R.slab(p, o)`, `R.text(p, txt, sz, x, y, o)`, `R.hudPill{ Parent, W, H, Fam, Icon, Text }`, `R.portrait(p, model, pos, sz, z)` (live `ViewportFrame` framing!).
- **`require(StudUI.StudSlabUI)`**: Flat-slab Montserrat variant (`S.Window`, `S.Slab`, `S.Card`, `S.PriceTag`, `S.Press`).
- **`require(StudUI.UIFocus)`**: `UIFocus.Push(name, { MainHUD = true })` hides competing HUDs cleanly.

## Standalone Fallback (If `StudUI` Module Is Absent)
Even without installing the module, replicate the real 3-layer Stud depth cleanly:
```lua
-- 1. Outer dark frame (#1b1b1b, UICorner 12, UIStroke 4)
-- 2. Colored bottom 3D lip (Height 7px, anchored bottom, slightly darker hue)
-- 3. Bright inset face (White base + vertical UIGradient + tiled stud ImageLabel)
local studs = Instance.new("ImageLabel")
studs.Image = "rbxassetid://99680301410340" -- real MIT StudUI 4x4 tile
studs.ImageTransparency = 0.86
studs.ScaleType = Enum.ScaleType.Tile
studs.TileSize = UDim2.fromScale(1 / cols, 1 / rows) -- whole studs only!
studs.BackgroundTransparency = 1
studs.Size = UDim2.fromScale(1, 1)
studs.Parent = face
```
- **Card Grid Checklist**: Reserve **top 50%** for icon (`ViewportFrame` or `UI.icon(...)`), **next 16%** for item title (`FredokaOne` + dark `UIStroke`), **next 14%** for price tag, **bottom 20%** for chunky `BUY` button. **Zero overlapping digits!**
- **Bottom Navigation Tabs**: Center cleanly above mobile touch margins (`AnchorPoint = (0.5, 1)`, `Position = (0.5, 0, 1, -14)`), highlight active tab with brighter hue + lift.
