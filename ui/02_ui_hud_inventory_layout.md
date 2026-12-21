# UI HUD, Inventory & Modal Layouts

Reusable container hierarchies for status bars, hotbars, slot grids, and modals with mobile touch and gamepad focus hygiene.

## Status Bar Hierarchy (HP / Mana / Stamina)
- `BarRoot` (`Frame` + `UICorner` + `UIStroke`, `ClipsDescendants = true`) -> `LagFill` (`ZIndex=1`, delayed drain) -> `Fill` (`ZIndex=2`, semantic color) -> `ValueLabel` (`ZIndex=3`).
- `Fill.Size = UDim2.fromScale(math.clamp(cur / math.max(maxVal, 1), 0, 1), 1)` avoids bleed and `NaN` on spawn.

## Hotbar & Inventory Slot Grid
- **Hotbar**: horizontal `UIListLayout` (`Center`, `Padding = UDim.new(0, 8)`), `AnchorPoint = (0.5, 1)`, `Position = UDim2.new(0.5, 0, 1, -16)`.
- **Grid**: `ScrollingFrame` (`AutomaticCanvasSize = Y`, `CanvasSize = UDim2.new()`) + `UIPadding` (8px) + `UIGridLayout` (`CellSize = 64x64`, `CellPadding = 8x8`).
- Slots: `UICorner`, `UIStroke` (`1.5`), icon `ImageLabel`, keybind/stack `TextLabel`.

```lua
--!strict
local function makeSlotGrid(parent: ScrollingFrame, cellPx: number): UIGridLayout
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 8)
	pad.PaddingBottom = UDim.new(0, 8)
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingRight = UDim.new(0, 8)
	pad.Parent = parent

	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(cellPx, cellPx) -- >= 44 for touch
	grid.CellPadding = UDim2.fromOffset(8, 8)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = parent
	parent.AutomaticCanvasSize = Enum.AutomaticSize.Y
	parent.CanvasSize = UDim2.new()
	return grid
end
```

## Modal Overlay, Close UX & Mobile Targets
- Full-screen `Dimmer` `TextButton` (`AutoButtonColor = false`, `Text = ""`, black `0.45` transparency, `ZIndex = 50`). Close on dimmer click, `Escape`/`ButtonB`, or `CloseBtn`.
- Modal card (`ZIndex = 51`): `AnchorPoint = (0.5, 0.5)`, `UISizeConstraint` (`Min 280x180`, `Max 640x520`).
- **Touch targets**: >= **44x44px** (`MinSize = Vector2.new(44, 44)`); keep clear of thumbstick (bottom-left) and jump (bottom-right).

## Gamepad Focus & Text Hygiene
```lua
--!strict
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local function openModal(dimmer: GuiObject, firstFocus: GuiObject)
	dimmer.Visible = true
	if UserInputService.GamepadEnabled then
		GuiService.SelectedObject = firstFocus
	end
end

local function closeModal(dimmer: GuiObject, restoreTo: GuiObject?)
	dimmer.Visible = false
	GuiService.SelectedObject = if UserInputService.GamepadEnabled then restoreTo else nil
end
```
- **Text scaling**: whenever `TextScaled = true`, attach a `UITextSizeConstraint` (`MinTextSize = 10`, `MaxTextSize = 22`) so labels never blow up on 4K or turn microscopic on phones.
- Set `Selectable = true` on interactive buttons and `NextSelection*` only where automatic navigation fails.
