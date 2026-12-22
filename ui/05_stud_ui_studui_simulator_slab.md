# StudUI — Chunky Roblox Simulator UI (`archieharris0n/StudUI`, MIT)

AI-readable guide for the **real `ReplicatedStorage.StudUI`** library (16 modules, 390 outlined icons). Works with **text LLMs** — no Vision required!

## Core Setup (When `ReplicatedStorage.StudUI` Is Installed)
```lua
local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("StudUI"))
local screen = Instance.new("ScreenGui")
screen.Name = "ShopScreen"; screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screen.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local root = UI.root(screen) -- 1013px reference height; auto-scales!

local win = UI.window(screen, root, { W = 632, H = 488, Title = "Shop", Bar = UI.BAR.purple })
local w = win.Window -- content coords; header ends at y = 104
local card = UI.card(w, { X = 28, Y = 122, W = 178, H = 216, Outline = 4 })
UI.button(w, { X = 45, Y = 368, W = 218, H = 76, Text = "BUY", Face = UI.BUTTON.green.Face, Band = UI.BUTTON.green.Band, Lip = UI.BUTTON.green.Lip, OnClick = function() end })
win.Open()
```

## Real Verified Shared Assets (MIT `StudUI.Theme`)
- Stud 4x4 tile: `UI.STUDS = "rbxassetid://99680301410340"`
- Sunburst: `UI.ASSETS.Sunburst = "rbxassetid://84262206339086"`
- Lock: `UI.ASSETS.Lock = "rbxassetid://105501482024573"` · Moon: `UI.ASSETS.Moon = "rbxassetid://95062811131414"`
- 390 outlined icons: `UI.icon("Green Cash")`, `UI.icon("Golden Coin")`, `UI.icon("Blue Diamond")`, `UI.icon("Golden Shopping Cart")`, `UI.icon("Backpack")`, `UI.icon("Settings 1")`, `UI.icon("Music ON")`, `UI.icon("Sound ON")` (NEVER invent other `rbxassetid://` digits!).
- Fonts & ink: `FredokaOne` (`UI.FONT`), outline `Color3.fromHex("1b1b1b")` (`UI.DARK`), text outline `rgb(26,20,46)`.

## Mandatory Design Rules (Shipped Simulator)
1. **NO emojis anywhere** — use `UI.ICON.*` / `UI.icon(...)` images or plain text.
2. **Gradients on ALL buttons & cards** (light top -> base -> darker bottom), NEVER flat blocks. Use **`BackgroundColor3 = white`** under every `UIGradient` (it multiplies!).
3. **Whole aligned studs**: `UI.fitStuds(parent, { W, H, Top, Bottom, Cell|Rows, Alpha, ZIndex })` (`TileSize = UDim2.fromScale(1/cols, 1/rows)`). Never spawn a frame per stud or use fixed pixel `TileSize`.
4. **One main window open at a time**: Always open/close via `win.Open()` / `win.Close()` (never flip `.Visible`/`.Enabled` directly). Pop-ups use `Main = false`.
5. **Price NEVER overlaps `BUY`**: Place icon top, short title middle, price ABOVE the button (separate row), chunky green `BUY` button bottom. Keep close `X` identical (`closeTile`) across windows.
6. **Zero clutter**: One shared `UI.shine` clock (every 5s), no confetti, quiet bubble pop (`0.35`).

## API Quick Map
`UI.slab` · `UI.window` · `UI.card` · `UI.cardDim` · `UI.button` (`UI.BUTTON.green|red|purple|grey`) · `UI.progressBar` -> `.Set(f, t)` · `UI.toggle` · `UI.tile` · `UI.pillButton` · `UI.statRow` · `UI.badge` · `UI.confirm` · `UI.countTo` · `UI.tooltip`.
