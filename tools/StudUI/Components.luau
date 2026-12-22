-- StudUI.Components: ready-made widgets built from the other modules. Every size is in reference pixels
-- and measured to the OUTSIDE of the outline. They work in both Sibling and Global ZIndex screens.
local TweenService = game:GetService("TweenService")

return function(UI)
	-- Studded button (Rebirth! / Skip / Claim / Drop! style): outline, white top rim, gradient face with studs,
	-- light band + dark lip, centred sticker label.
	-- opts: Name, X, Y, W, H, Face (ColorSequence), Band, Lip (hex), SideRim (hex, optional), Outline (3),
	--       OutlineColour, Text, TextSize (40), OnClick, Hover, ZIndex (3)
	-- returns { Frame, Gradient, Band, Lip, Label, SetColours(face, band, lip) }
	function UI.button(parent: Instance, o)
		local t, z = o.Outline or 3, o.ZIndex or 3
		local iw, ih = o.W - 2 * t, o.H - 2 * t
		local f = UI.solid(parent, o.Name or "Button", UDim2.fromOffset(o.X + t, o.Y + t), UDim2.fromOffset(iw, ih), Color3.new(1, 1, 1), z)
		f.ClipsDescendants = true
		UI.stroke(f, t, o.OutlineColour or Color3.new(0, 0, 0), true)
		local g = UI.gradientFill(f, o.Face or UI.seq({ "87fc14", "58e322", "20d128" }), 90)
		UI.fitStuds(f, { Top = 3, Bottom = 8, Cell = 25, ZIndex = z })
		UI.solid(f, "TopRim", UDim2.new(), UDim2.new(1, 0, 0, 3), Color3.fromHex("fefdfd"), z + 1)
		if o.SideRim then
			UI.solid(f, "LeftRim", UDim2.fromOffset(0, 3), UDim2.new(0, 3, 1, -11), Color3.fromHex(o.SideRim), z + 1)
			UI.solid(f, "RightRim", UDim2.new(1, -3, 0, 3), UDim2.new(0, 3, 1, -11), Color3.fromHex(o.SideRim), z + 1)
		end
		local band = UI.solid(f, "Band", UDim2.new(0, 0, 1, -8), UDim2.new(1, 0, 0, 4), Color3.fromHex(o.Band or "5fde68"), z + 1)
		local lip = UI.solid(f, "Lip", UDim2.new(0, 0, 1, -4), UDim2.new(1, 0, 0, 4), Color3.fromHex(o.Lip or "169916"), z + 1)
		local label = o.Text and UI.label(f, o.Text, o.TextSize or 40, iw / 2, ih / 2 - 2, z + 2, { W = iw - 16, Stroke = 4 }) or nil
		if o.OnClick then UI.press(f, o.OnClick, { Hover = o.Hover }) end
		local api = { Frame = f, Gradient = g, Band = band, Lip = lip, Label = label }
		function api.SetColours(face: ColorSequence, bandHex: string, lipHex: string)
			g.Color = face
			band.BackgroundColor3 = Color3.fromHex(bandHex)
			lip.BackgroundColor3 = Color3.fromHex(lipHex)
		end
		return api
	end

	-- colour presets for UI.button (Face, Band, Lip)
	UI.BUTTON = {
		green = { UI.seq({ "87fc14", "58e322", "20d128" }), "5fde68", "169916" },
		red = { UI.seq({ "fe0303", "fe0303" }), "fe4d4d", "990000" },
		purple = { UI.seq({ "d53afe", "bb2ffd", "9c21fe" }), "a654fe", "4f1a99" },
		grey = { UI.seq({ "a3a3a3", "6e6e6e" }), "8a8a8a", "4a4a4a" },
		softRed = { UI.seq({ "fa5c5c", "d84040" }), "d15e5e", "861919" },
	}

	-- Progress bar with a dark track, grey inner edge and a striped fill whose stripes scroll.
	-- opts: Name, X, Y, W, H, Fill (ColorSequence), TextSize (37), ZIndex (3)
	-- returns { Frame, Fill, Label, Set(fraction, text?) }
	function UI.progressBar(parent: Instance, o)
		local z = o.ZIndex or 3
		local track = UI.solid(parent, o.Name or "Progress", UDim2.fromOffset(o.X + 3, o.Y + 3), UDim2.fromOffset(o.W - 6, o.H - 6), Color3.fromHex("202020"), z)
		track.ClipsDescendants = true
		UI.stroke(track, 3, UI.DARK, true)
		local edge = UI.solid(track, "Edge", UDim2.fromOffset(3, 3), UDim2.new(1, -6, 1, -6), Color3.new(), z)
		edge.BackgroundTransparency = 1
		UI.stroke(edge, 3, Color3.fromHex("363636"), true)
		local fill = UI.solid(track, "Fill", UDim2.new(), UDim2.fromScale(0, 1), Color3.new(1, 1, 1), z + 1)
		fill.ClipsDescendants = true
		UI.gradientFill(fill, o.Fill or UI.seq({ "92f814", "86ef18", "66c91b", "51bb1f", "44c225" }), 90)
		local stripes = UI.solid(fill, "Stripes", UDim2.new(), UDim2.new(1, 88, 1, 0), Color3.new(), z + 1)
		stripes.BackgroundTransparency = 1
		TweenService:Create(stripes, TweenInfo.new(0.9, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), { Position = UDim2.fromOffset(-44, 0) }):Play()
		for i = -2, math.ceil(o.W / 44) + 2 do
			local st = UI.solid(stripes, "Stripe", UDim2.fromOffset(i * 44, o.H / 2 - 4), UDim2.fromOffset(20, o.H * 2.2), Color3.fromHex("d6ff9a"), z + 1)
			st.AnchorPoint = Vector2.new(0.5, 0.5)
			st.BackgroundTransparency = 0.75
			st.Rotation = 40
		end
		UI.solid(fill, "TopRim", UDim2.new(), UDim2.new(1, 0, 0, 3), Color3.fromHex("fffffe"), z + 2)
		UI.solid(fill, "Band", UDim2.new(0, 0, 1, -4), UDim2.new(1, 0, 0, 4), Color3.fromHex("77d269"), z + 2)
		local label = UI.label(track, "", o.TextSize or 37, (o.W - 6) / 2, (o.H - 6) / 2 + 1, z + 3)
		local api = { Frame = track, Fill = fill, Label = label }
		function api.Set(fraction: number, text: string?)
			TweenService:Create(fill, TweenInfo.new(0.25, Enum.EasingStyle.Quad), { Size = UDim2.fromScale(math.clamp(fraction, 0, 1), 1) }):Play()
			if text then label.Text = text end
		end
		return api
	end

	-- On / off toggle (Slow Mode style): see-through brown track, lighter inner rim, red / green knob.
	-- opts: X, Y, W (231), H (61), Label (text above), LabelSize (34), Value, OnChanged(value)
	-- returns { Frame, Set(value, animate?), Get() }
	function UI.toggle(parent: Instance, o)
		local W, H = o.W or 231, o.H or 61
		if o.Label then
			UI.text(parent, o.Label, o.LabelSize or 34, { Size = UDim2.fromOffset(W, 36), Position = UDim2.fromOffset(o.X, o.Y - 38), Stroke = 3 })
		end
		local track = Instance.new("TextButton")
		track.Name = o.Name or "Toggle"
		track.Text = ""
		track.AutoButtonColor = false
		track.Position = UDim2.fromOffset(o.X + 4, o.Y + 4)
		track.Size = UDim2.fromOffset(W - 8, H - 8)
		UI.centre(track)
		track.BackgroundTransparency = 0.3
		track.Parent = parent
		UI.corner(track, math.floor((H - 8) / 2))
		UI.stroke(track, 4, UI.DARK, true)
		local rim = UI.solid(track, "Rim", UDim2.fromOffset(4, 4), UDim2.new(1, -8, 1, -8), Color3.new(), 1)
		rim.BackgroundTransparency = 1
		UI.corner(rim, math.floor((H - 16) / 2))
		UI.stroke(rim, 4, Color3.fromHex("c79a7d"), true).Transparency = 0.55
		local sc = Instance.new("UIScale")
		sc.Parent = track
		local ks = H - 15
		local knob = UI.solid(track, "Knob", UDim2.new(0, 3, 0.5, 0), UDim2.fromOffset(ks, ks), Color3.new(1, 1, 1), 2)
		knob.AnchorPoint = Vector2.new(0, 0.5)
		UI.corner(knob, math.floor(ks / 2))
		local ring = UI.stroke(knob, 3, Color3.fromHex("b61212"), true)
		local kg = UI.gradient(knob, Color3.new(), Color3.new())
		local value = o.Value == true
		local api = { Frame = track }
		function api.Set(v: boolean, animate: boolean?)
			value = v
			local goal = v and UDim2.new(1, -(ks + 3), 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
			if animate then TweenService:Create(knob, TweenInfo.new(0.18, Enum.EasingStyle.Quad), { Position = goal }):Play() else knob.Position = goal end
			track.BackgroundColor3 = Color3.fromHex(v and "12301a" or "241510")
			kg.Color = v and UI.seq({ "7dff5a", "1ca83a" }) or UI.seq({ "f91717", "a00f0f" })
			ring.Color = Color3.fromHex(v and "168a2c" or "b61212")
		end
		function api.Get() return value end
		track.MouseEnter:Connect(function()
			UI.sound("Hover")
			TweenService:Create(sc, TweenInfo.new(0.1), { Scale = 1.04 }):Play()
		end)
		track.MouseLeave:Connect(function() TweenService:Create(sc, TweenInfo.new(0.1), { Scale = 1 }):Play() end)
		track.Activated:Connect(function()
			UI.sound("Click")
			api.Set(not value, true)
			if o.OnChanged then o.OnChanged(value) end
		end)
		api.Set(value, false)
		return api
	end

	-- Square HUD tile (Shop / Rebirth / Index style): studded slab, big icon on top, label along the bottom.
	-- opts: Name, Position (UDim2), Size (Vector2), Icon, Label, LabelSize, Top, Bottom, Lip (Color3), OnClick,
	--       Hover ("wiggle"), SmallIcon (true: smaller icon sitting higher), Float (true)
	-- returns holder, icon
	function UI.tile(parent: Instance, o): (Frame, GuiObject)
		local size: Vector2 = o.Size
		local holder = UI.slab(parent, {
			Name = o.Name, Size = UDim2.fromOffset(size.X, size.Y), Position = o.Position,
			Top = o.Top, Bottom = o.Bottom, Lip = o.Lip, Radius = 14, LipHeight = 8,
		})
		local iconSize = o.SmallIcon and size.X * 0.64 or (o.Label and size.X * 0.82 or size.X * 0.86)
		local icon = UI.image(holder, o.Icon, {
			Size = UDim2.fromOffset(iconSize, iconSize), AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, o.SmallIcon and 8 or (o.Label and -2 or (size.Y - 8 - iconSize) / 2)), ZIndex = 5,
		})
		if o.Label then
			UI.text(holder, o.Label, o.LabelSize or math.floor(size.X * 0.33), {
				Size = UDim2.new(1, 0, 0, math.floor(size.X * 0.34)), AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 1, -8), ZIndex = 6,
			})
		end
		if o.Float ~= false then UI.float(icon, 5, 2.2 + math.random() * 0.8) end
		if o.OnClick then UI.press(holder, o.OnClick, { Icon = icon, Hover = o.Hover or "wiggle" }) end
		return holder, icon
	end

	-- Wide top-bar button (Trails / Plot / Sell style): icon inside the left end, label centred to its right.
	-- opts: Name, Position (UDim2), AnchorPoint, W, H, Icon, IconSize, IconX, Label, TextSize, TextX,
	--       Top, Bottom, Lip (Color3), StudRows, OnClick, Hover ("pop")
	-- returns holder, icon
	function UI.pillButton(parent: Instance, o): (Frame, GuiObject)
		local w, h = o.W, o.H
		local holder = UI.slab(parent, {
			Name = o.Name, Size = UDim2.fromOffset(w, h), AnchorPoint = o.AnchorPoint or Vector2.new(0.5, 0), Position = o.Position,
			Top = o.Top, Bottom = o.Bottom, Lip = o.Lip, Radius = 10, LipHeight = 8, StudRows = o.StudRows,
		})
		local iconSize = o.IconSize or math.floor(h * 0.62)
		local icon = UI.image(holder, o.Icon, {
			Size = UDim2.fromOffset(iconSize, iconSize), AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(o.IconX or 37, (h - 8) / 2), ZIndex = 5,
		})
		UI.text(holder, o.Label or "", o.TextSize or math.floor(h * 0.55), {
			Size = UDim2.fromOffset(w, h - 8), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(o.TextX or (w + 60) / 2, 0), ZIndex = 6,
		})
		UI.float(icon, 3, 2.2 + math.random() * 0.8)
		if o.OnClick then UI.press(holder, o.OnClick, { Icon = icon, Hover = o.Hover or "pop" }) end
		return holder, icon
	end

	-- Stat row (bottom-left stack style): floating icon + slanted gradient number.
	-- opts: Icon, IconSize (60), TextSize (56), Gradient (ColorSequence), Width (380), LayoutOrder
	-- returns text, row (the icon is row.IconFloat.Icon)
	function UI.statRow(parent: Instance, o): (TextLabel, Frame)
		local iconSize, width = o.IconSize or 60, o.Width or 380
		local row = Instance.new("Frame")
		row.BackgroundTransparency = 1
		row.Size = UDim2.fromOffset(width, iconSize)
		row.LayoutOrder = o.LayoutOrder or 0
		row.Parent = parent
		local ic = UI.image(row, o.Icon, { Name = "Icon", Size = UDim2.fromOffset(iconSize, iconSize) })
		UI.float(ic, 3, 2.4 + (o.LayoutOrder or 0) * 0.35)
		local t = UI.text(row, "", o.TextSize or 56, {
			AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, iconSize + 10, 0.5, 0),
			Size = UDim2.fromOffset(width - iconSize - 10, iconSize), TextXAlignment = Enum.TextXAlignment.Left,
		})
		t.FontFace = UI.FONT_ITALIC
		local g = Instance.new("UIGradient")
		g.Rotation = 90
		g.Color = o.Gradient or UI.seq({ "83ed11", "99f912", "6eee22" })
		g.Parent = t
		local sc = Instance.new("UIScale")
		sc.Parent = t
		return t, row
	end
	-- Count-up numbers: animates a label from the number it shows now to `value` (ease-out), formatting each
	-- frame with format(number) -> string. The first call just sets it. Runs on the shared animation loop.
	-- e.g. UI.countTo(cashText, cash, function(n) return "$" .. Short(n) end)
	local counting: { [TextLabel]: { from: number, to: number, t0: number, dur: number, now: number } } = {}
	function UI.countTo(label: TextLabel, value: number, format: (number) -> string, duration: number?)
		local st = counting[label]
		if not st then
			counting[label] = { from = value, to = value, t0 = 0, dur = 0, now = value }
			label.Text = format(value)
			return
		end
		if st.to == value then return end
		st.from, st.to, st.t0, st.dur = st.now, value, os.clock(), duration or 0.5
		if st.running then return end
		st.running = true
		UI._addTicker(function(now)
			if not label.Parent then counting[label] = nil return false end
			local a = math.clamp((now - st.t0) / math.max(st.dur, 1e-3), 0, 1)
			local eased = 1 - (1 - a) ^ 3
			st.now = st.from + (st.to - st.from) * eased
			label.Text = format(a >= 1 and st.to or st.now)
			if a >= 1 then st.now = st.to st.running = false return false end
			return true
		end)
	end

	-- Tooltip: a small dark bubble with sticker text that follows the mouse while hovering `gui`
	-- (mouse only; nothing on touch screens). One bubble is shared per ScreenGui.
	local UIS = game:GetService("UserInputService")
	local bubbles: { [Instance]: TextLabel } = {}
	local function bubbleFor(gui: GuiObject): TextLabel?
		local layer = gui:FindFirstAncestorWhichIsA("ScreenGui")
		if not layer then return nil end
		local b = bubbles[layer]
		if b and b.Parent then return b end
		local root = layer:FindFirstChild("Root") or layer
		b = Instance.new("TextLabel")
		b.Name = "Tooltip"
		b.FontFace = UI.FONT
		b.TextSize = 26
		b.TextColor3 = Color3.new(1, 1, 1)
		b.BackgroundColor3 = Color3.fromRGB(20, 18, 26)
		b.BackgroundTransparency = 0.15
		b.AutomaticSize = Enum.AutomaticSize.XY
		b.Size = UDim2.fromOffset(0, 0)
		b.AnchorPoint = Vector2.new(0.5, 1)
		b.ZIndex = 200
		b.Visible = false
		UI.corner(b, 10)
		UI.stroke(b, 3, UI.DARK, true)
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 12), UDim.new(0, 12)
		pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 6), UDim.new(0, 6)
		pad.Parent = b
		local ts = Instance.new("UIStroke")
		ts.Thickness = 2
		ts.Color = UI.DARK
		ts.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
		ts.Parent = b
		local sc = Instance.new("UIScale")
		sc.Parent = b
		b.Parent = root
		bubbles[layer] = b :: TextLabel
		return b
	end
	function UI.tooltip(gui: GuiObject, text: string)
		local target = (gui:FindFirstChild("Hit") :: GuiObject?) or gui -- press() puts an invisible hit area on top
		local hovering = false
		local function place(b: TextLabel)
			local root = b.Parent :: GuiObject
			local p = UI.toRoot(root, UIS:GetMouseLocation())
			b.Position = UDim2.fromOffset(p.X, p.Y - 26)
		end
		target.MouseEnter:Connect(function()
			if UIS.TouchEnabled and not UIS.MouseEnabled then return end
			local b = bubbleFor(gui)
			if not b then return end
			hovering = true
			b.Text = text
			place(b)
			b.Visible = true
			local sc = b:FindFirstChildOfClass("UIScale") :: UIScale
			sc.Scale = 0.6
			TweenService:Create(sc, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		end)
		target.MouseMoved:Connect(function()
			local b = bubbles[gui:FindFirstAncestorWhichIsA("ScreenGui") :: Instance]
			if hovering and b then place(b) end
		end)
		target.MouseLeave:Connect(function()
			hovering = false
			local b = bubbles[gui:FindFirstAncestorWhichIsA("ScreenGui") :: Instance]
			if b and b.Text == text then b.Visible = false end
		end)
	end

	-- Yes / No dialog in a small window (its own ScreenGui on top of everything).
	-- opts: Title ("Are you sure?"), Text, Yes ("Yes"), No ("No"), OnYes(), OnNo(), Bar (UI.BAR.red)
	-- `anyGui` is any ScreenGui of yours (used to find the PlayerGui).
	function UI.confirm(anyGui: Instance, o)
		local playerGui = anyGui:FindFirstAncestorWhichIsA("PlayerGui") or anyGui.Parent
		local screen = Instance.new("ScreenGui")
		screen.Name = "StudUIConfirm"
		screen.ResetOnSpawn = false
		screen.DisplayOrder = 100
		screen.Enabled = false
		screen.Parent = playerGui
		local root = UI.root(screen)
		local W, H = 560, 340
		-- Main = false: the dialog sits on top of the window that asked, it doesn't close it
		local win = UI.window(screen, root, { W = W, H = H, Title = o.Title or "Are you sure?", Bar = o.Bar or UI.BAR.red, Main = false })
		local body = UI.text(win.Window, o.Text or "", 34, {
			Position = UDim2.fromOffset(30, 118), Size = UDim2.fromOffset(W - 60, 104), TextWrapped = true, ZIndex = 5, Stroke = 3,
		})
		;(body:FindFirstChildOfClass("UIStroke") :: UIStroke).Color = UI.DARK
		local done = false
		local function finish(yes: boolean, alreadyClosing: boolean?)
			if done then return end
			done = true
			if not alreadyClosing then win.Close() end
			task.delay(0.2, function() screen:Destroy() end)
			if yes then if o.OnYes then o.OnYes() end elseif o.OnNo then o.OnNo() end
		end
		local g, r = UI.BUTTON.green, UI.BUTTON.red
		UI.button(win.Window, { Name = "Yes", X = 40, Y = H - 104, W = 225, H = 76, Text = o.Yes or "Yes", TextSize = 44,
			Face = g[1], Band = g[2], Lip = g[3], OnClick = function() finish(true) end })
		UI.button(win.Window, { Name = "No", X = W - 40 - 225, Y = H - 104, W = 225, H = 76, Text = o.No or "No", TextSize = 44,
			Face = r[1], Band = r[2], Lip = r[3], OnClick = function() finish(false) end })
		-- the X counts as No
		local x = win.CloseTile:FindFirstChild("Hit") :: TextButton?
		if x then x.Activated:Connect(function() finish(false, true) end) end
		win.Open()
		return { Close = function() finish(false) end }
	end

end
