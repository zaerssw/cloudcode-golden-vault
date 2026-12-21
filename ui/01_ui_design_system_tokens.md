# UI Design System & Tokens

Build resolution-independent Roblox UI from shared tokens, constraints, and safe-area rules instead of hardcoded pixel boxes.

## Layout Rules: Scale vs Offset & Safe Area
| Use | Prefer | Avoid |
|---|---|---|
| Panels, windows, HUD roots | `Scale` (`UDim2.fromScale(0.42, 0.52)`) + `UISizeConstraint` | Fixed `UDim2.fromOffset(700, 500)` |
| Padding, gaps, borders, icon size | `Offset` (`UIPadding`, `UIStroke`, `4/8px` grid) | Tiny fractional offsets for 1px lines |
| Cards, slots, icons | `UIAspectRatioConstraint` (`1` square, `1.6` card) | Unconstrained `Scale` stretch |
| Responsive rows/bars | `UIListLayout` + `UIFlexItem` (`Enum.UIFlexMode.Fill`/`Grow`) | Manual `Position.X` sibling math |

- Set `ScreenGui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets` (`IgnoreGuiInset = false`) so topbar/notches never overlap HUD; only dimmers use `DeviceSafeInsets` or `None`.
- `AnchorPoint`: `(0.5, 0.5)` centered modals, `(0, 1)` bottom-left HUD, `(1, 0)` top-right counters.
- Zero overlapping hardcoded pixels: group siblings under `UIListLayout`, `UIGridLayout`, or anchored edges.

## Spacing & Typography Scale (4/8px Rhythm)
- **Spacing**: `xs=4`, `sm=8`, `md=12`, `lg=16`, `xl=24`, `xxl=32` px.
- **Radius**: `sm=6`, `md=10`, `lg=14`, `pill=999` px (`UICorner`).
- **Type roles** (`Enum.Font.Gotham*` or `BuilderSans*`):

| Token | Base px | Weight | Use |
|---|---|---|---|
| `header` | `28` | `Bold` | Modal/screen titles |
| `title` | `20` | `SemiBold` | Section headers, card names |
| `body` | `15` | `Regular` | Descriptions, buttons |
| `caption` | `12` | `Medium` | Keybinds, badges, timestamps |

## WCAG Contrast & Semantic Tokens Module
Maintain >= **4.5:1** contrast for body text (and >= **3.0:1** for large text/icons) against its container background. Never hardcode colors inside UI builders.

```lua
--!strict
local Theme = {}

Theme.Color = {
	bg = Color3.fromHex("#0F1117"),      -- app backdrop
	surface = Color3.fromHex("#181C26"), -- cards & modals
	surfaceAlt = Color3.fromHex("#222836"),
	border = Color3.fromHex("#30384A"),
	text = Color3.fromHex("#F1F5F9"),    -- >12:1 on surface
	textMuted = Color3.fromHex("#A0AEC0"), -- >5.8:1 on surface
	accent = Color3.fromHex("#3B82F6"),  -- primary CTA
	success = Color3.fromHex("#22C55E"),
	warning = Color3.fromHex("#F59E0B"),
	danger = Color3.fromHex("#EF4444"),
}

Theme.Space = { xs = 4, sm = 8, md = 12, lg = 16, xl = 24, xxl = 32 }
Theme.Radius = { sm = 6, md = 10, lg = 14, pill = 999 }
Theme.Type = { header = 28, title = 20, body = 15, caption = 12 }

function Theme.applyCard(frame: Frame): UIStroke
	frame.BackgroundColor3 = Theme.Color.surface
	frame.BorderSizePixel = 0
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, Theme.Radius.md)
	corner.Parent = frame
	local stroke = Instance.new("UIStroke")
	stroke.Color = Theme.Color.border
	stroke.Thickness = 1
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = frame
	return stroke
end

return Theme
```

- Test UI at `1280x720`, `1920x1080`, `844x390` (mobile landscape), and `390x844` (portrait) in Studio Device Emulator.
