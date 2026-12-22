-- StudUI.Window: reward-style windows. Measured from reference screenshots:
-- header (y from the window's outer top): 0-3 black outline, 4-8 soft rim, 9-89 face (studs + sheen),
-- 90-94 light band, 95-99 dark lip, 100-103 black line. Content starts at y 104.
local TweenService = game:GetService("TweenService")

return function(UI)
	local RAINBOW = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHex("fe4b4b")), ColorSequenceKeypoint.new(0.035, Color3.fromHex("fe4b4b")),
		ColorSequenceKeypoint.new(0.07, Color3.fromHex("fe418c")), ColorSequenceKeypoint.new(0.132, Color3.fromHex("fe28db")),
		ColorSequenceKeypoint.new(0.214, Color3.fromHex("e74cfe")), ColorSequenceKeypoint.new(0.293, Color3.fromHex("bca9fe")),
		ColorSequenceKeypoint.new(0.375, Color3.fromHex("58bbfe")), ColorSequenceKeypoint.new(0.457, Color3.fromHex("6eebfe")),
		ColorSequenceKeypoint.new(0.542, Color3.fromHex("49fef2")), ColorSequenceKeypoint.new(0.624, Color3.fromHex("06fea0")),
		ColorSequenceKeypoint.new(0.706, Color3.fromHex("60fe1e")), ColorSequenceKeypoint.new(0.786, Color3.fromHex("c2fe05")),
		ColorSequenceKeypoint.new(0.868, Color3.fromHex("fef615")), ColorSequenceKeypoint.new(0.944, Color3.fromHex("feb338")),
		ColorSequenceKeypoint.new(1, Color3.fromHex("fe4b4b")),
	})

	-- title bar colour presets (sampled from screenshots). Make your own with the same fields:
	-- Face (ColorSequence, top to bottom), Side, Band, Lip (hex); optional Rotation + BandSeq/LipSeq for diagonals.
	UI.BAR = {
		green = { Face = UI.seq({ "a6fa4b", "26e81e", "18b40e" }), Side = "b6f7b3", Band = "5dc756", Lip = "006603" },
		purple = { Face = UI.seq({ "f84efe", "dc2bfc", "c205fa" }), Side = "e7a0fc", Band = "ae50df", Lip = "55037e" },
		red = { Face = UI.seq({ "ff3a3a", "ff2a2a", "f21b1b" }), Side = "fdcbcb", Band = "ff4e4e", Lip = "990000" },
		blue = { Face = UI.seq({ "5fd0ff", "1e9bff", "1270d6" }), Side = "b3e6ff", Band = "58a8e6", Lip = "0b3f8a" },
		orange = { Face = UI.seq({ "ffc24a", "ff9a1e", "f07a0e" }), Side = "ffe0a8", Band = "ffb04e", Lip = "9a4a00" },
		rainbow = { Face = RAINBOW, Rotation = -72.7, Side = "ffffff",
			BandSeq = UI.shade(RAINBOW, Color3.new(1, 1, 1), 0.35), LipSeq = UI.shade(RAINBOW, Color3.new(0, 0, 0), 0.45) },
	}

	-- the X tile: 73x76 at (W-86, 11). Flat red, white top rim, pink side rims, light band + dark lip.
	function UI.closeTile(window: Instance, W: number): Frame
		local close = UI.solid(window, "Close", UDim2.fromOffset(W - 86 + 3, 11 + 3), UDim2.fromOffset(67, 70), Color3.fromHex("ff0000"), 5)
		UI.stroke(close, 3, UI.DARK, true)
		UI.solid(close, "TopRim", UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 3), Color3.fromHex("fffefe"), 5)
		UI.solid(close, "LeftRim", UDim2.fromOffset(0, 3), UDim2.new(0, 3, 1, -10), Color3.fromHex("ffa6a6"), 5)
		UI.solid(close, "RightRim", UDim2.new(1, -3, 0, 3), UDim2.new(0, 3, 1, -10), Color3.fromHex("ffa6a6"), 5)
		UI.solid(close, "Band", UDim2.new(0, 0, 1, -7), UDim2.new(1, 0, 0, 3), Color3.fromHex("ff4c4c"), 5)
		UI.solid(close, "Lip", UDim2.new(0, 0, 1, -4), UDim2.new(1, 0, 0, 4), Color3.fromHex("990000"), 5)
		local x = UI.text(close, "X", 70, { Size = UDim2.new(1, 0, 1, -7), ZIndex = 6, Stroke = 4 })
		;(x:FindFirstChildOfClass("UIStroke") :: UIStroke).Color = UI.DARK
		return close
	end

	-- studded title bar across a window W wide. style = UI.BAR.<name>; size = title text size
	function UI.header(window: Instance, W: number, title: string, style, size: number): Frame
		local bar = UI.solid(window, "TitleBar", UDim2.fromOffset(4, 4), UDim2.fromOffset(W - 8, 96), Color3.new(1, 1, 1), 2)
		bar.ClipsDescendants = true
		UI.gradientFill(bar, style.Face, style.Rotation or 90)
		UI.fitStuds(bar, { Bottom = 10, Rows = 2, ZIndex = 2 })
		-- light shines: two soft diagonal sheens (like the references' glossy bars) ...
		local gloss = UI.solid(bar, "Gloss", UDim2.fromOffset(0, 0), UDim2.fromScale(1, 1), Color3.new(1, 1, 1), 3)
		local gg = Instance.new("UIGradient")
		gg.Rotation = -62
		gg.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 1), NumberSequenceKeypoint.new(0.32, 0.8),
			NumberSequenceKeypoint.new(0.4, 0.76), NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(0.58, 1),
			NumberSequenceKeypoint.new(0.64, 0.86), NumberSequenceKeypoint.new(0.69, 1), NumberSequenceKeypoint.new(1, 1),
		})
		gg.Parent = gloss
		-- ... and the same sweeping shine as the HUD buttons, on the shared clock (all sweep together)
		UI.shine(bar, 3, 0.2) -- a thick band on headers
		-- soft light rims fading in from the edges
		local function rim(name: string, pos: UDim2, sz: UDim2, rot: number)
			local f = UI.solid(bar, name, pos, sz, Color3.new(1, 1, 1), 4)
			local g = Instance.new("UIGradient")
			g.Rotation = rot
			g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 1) })
			g.Parent = f
		end
		rim("TopRim", UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 8), 90)
		rim("LeftRim", UDim2.fromOffset(0, 0), UDim2.new(0, 6, 0, 86), 0)
		rim("RightRim", UDim2.new(1, -6, 0, 0), UDim2.new(0, 6, 0, 86), 180)
		local band = UI.solid(bar, "Band", UDim2.fromOffset(0, 86), UDim2.new(1, 0, 0, 5), Color3.fromHex(style.Band or "ffffff"), 4)
		local lip = UI.solid(bar, "Lip", UDim2.fromOffset(0, 91), UDim2.new(1, 0, 0, 5), Color3.fromHex(style.Lip or "000000"), 4)
		-- diagonal styles: carry the face's diagonal colours on through the thin band and lip
		local BW, BH = W - 8, 96
		local function stripAt(cs: ColorSequence, y: number): ColorSequence
			local th = math.rad(style.Rotation or 90)
			local c, sn = math.cos(th), math.sin(th)
			local extent = (BW * math.abs(c) + BH * math.abs(sn)) * 3.04 -- measured Roblox spread for rotated gradients
			local pts = {}
			for k = 0, 19 do
				local x = BW * k / 19
				local t = 0.5 + ((x - BW / 2) * c + (y - BH / 2) * sn) / extent
				table.insert(pts, ColorSequenceKeypoint.new(k / 19, UI.evalSeq(cs, math.clamp(t, 0, 1))))
			end
			return ColorSequence.new(pts)
		end
		if style.BandSeq then UI.gradientFill(band, stripAt(style.BandSeq, 88.5), 0) end
		if style.LipSeq then UI.gradientFill(lip, stripAt(style.LipSeq, 93.5), 0) end
		UI.solid(window, "HeaderLine", UDim2.fromOffset(4, 100), UDim2.fromOffset(W - 8, 4), Color3.new(0, 0, 0), 2)
		local t = UI.text(bar, title, size, {
			Name = "Title", Position = UDim2.fromOffset(25, 5), Size = UDim2.new(1, -120, 0, 81),
			TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6, Stroke = 4,
		})
		;(t:FindFirstChildOfClass("UIStroke") :: UIStroke).Color = UI.DARK
		return bar
	end

	-- blur the 3D world behind open windows (counts open windows, clears when the last one closes)
	local blurCount = 0
	function UI.blur(on: boolean)
		blurCount = math.max(0, blurCount + (on and 1 or -1))
		local Lighting = game:GetService("Lighting")
		local b = Lighting:FindFirstChild("WindowBlur") :: BlurEffect?
		if not b then
			b = Instance.new("BlurEffect")
			b.Name = "WindowBlur"
			;(b :: BlurEffect).Size = 0
			;(b :: BlurEffect).Parent = Lighting
		end
		TweenService:Create(b :: BlurEffect, TweenInfo.new(0.25), { Size = blurCount > 0 and 14 or 0 }):Play()
	end

	-- Only one MAIN window open at a time: opening a main window closes whichever other main window is
	-- open. Pop-ups that sit on top of a window (UI.confirm) pass Main = false and leave it alone.
	local openMain: { [ScreenGui]: () -> () } = {}

	-- close every open main window (e.g. before a cutscene)
	function UI.closeAllWindows()
		for _, shut in table.clone(openMain) do shut() end
	end

	-- a window, W x H to the outside of its black outline, centred on screen.
	-- opts: W, H, Title, TitleSize (61), Bar (UI.BAR.<name>), Blur (true),
	--   Main (true: opening it closes any other open main window; false for pop-ups on top)
	-- returns { Window (put content in here, in window pixels), Bar, CloseTile, Top = 104, Open(), Close() }
	function UI.window(screen: ScreenGui, parent: Instance, opts)
		local W, H = opts.W, opts.H
		screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling -- the layers rely on children drawing over parents
		local window = Instance.new("Frame")
		window.Name = "Window"
		window.AnchorPoint = Vector2.new(0.5, 0.5)
		window.Position = UDim2.fromScale(0.5, 0.5)
		window.Size = UDim2.fromOffset(W, H)
		window.BackgroundTransparency = 1
		window.Parent = parent
		local sc = Instance.new("UIScale")
		sc.Parent = window
		-- panel: 4px black outline, 4px light grey inner edge, see-through dark hint
		local panel = UI.solid(window, "Panel", UDim2.fromOffset(4, 4), UDim2.fromOffset(W - 8, H - 8), Color3.fromRGB(20, 18, 26), 1)
		panel.BackgroundTransparency = 0.35
		UI.corner(panel, 2)
		UI.stroke(panel, 4, Color3.new(0, 0, 0), true)
		local edge = UI.solid(panel, "Edge", UDim2.fromOffset(4, 4), UDim2.new(1, -8, 1, -8), Color3.new(), 1)
		edge.BackgroundTransparency = 1
		UI.stroke(edge, 4, Color3.fromHex("bab0a9"), true)

		local bar = UI.header(window, W, opts.Title, opts.Bar or UI.BAR.green, opts.TitleSize or 61)
		local close = UI.closeTile(window, W)
		local useBlur = opts.Blur ~= false
		local isMain = opts.Main ~= false
		local shut: () -> ()
		local closing = false -- the close animation is running (reopening during it must win)

		local function open()
			if isMain then
				for other, closeOther in table.clone(openMain) do
					if other ~= screen then closeOther() end
				end
				openMain[screen] = shut
			end
			if (not screen.Enabled or closing) and useBlur then UI.blur(true) end
			closing = false
			screen.Enabled = true
			-- one quick, smooth grow (no tilt: a rotated window turns off ClipsDescendants)
			sc.Scale = 0.82
			TweenService:Create(sc, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		end
		shut = function()
			if openMain[screen] == shut then openMain[screen] = nil end
			if not screen.Enabled or closing then return end
			closing = true
			if useBlur then UI.blur(false) end
			local tw = TweenService:Create(sc, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.85 })
			tw.Completed:Once(function()
				if closing then screen.Enabled = false; closing = false end
			end)
			tw:Play()
		end
		UI.press(close, shut)
		return { Window = window, Bar = bar, CloseTile = close, Top = 104, Open = open, Close = shut }
	end

	-- A main window drawn by other code (e.g. a slab-style window from StudUI.StudSlabUI): gives it the same
	-- one-main-window rule, blur and grow / shrink animation as UI.window. frame = the window's root frame.
	-- opts: Blur (true). returns { Open(), Close() }
	function UI.mainWindow(screen: ScreenGui, frame: GuiObject, opts)
		opts = opts or {}
		local sc = Instance.new("UIScale")
		sc.Name = "OpenScale"
		sc.Parent = frame
		local useBlur = opts.Blur ~= false
		local shut: () -> ()
		local closing = false
		local function open()
			for other, closeOther in table.clone(openMain) do
				if other ~= screen then closeOther() end
			end
			openMain[screen] = shut
			if (not screen.Enabled or closing) and useBlur then UI.blur(true) end
			closing = false
			screen.Enabled = true
			sc.Scale = 0.82
			TweenService:Create(sc, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		end
		shut = function()
			if openMain[screen] == shut then openMain[screen] = nil end
			if not screen.Enabled or closing then return end
			closing = true
			if useBlur then UI.blur(false) end
			local tw = TweenService:Create(sc, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.85 })
			tw.Completed:Once(function()
				if closing then screen.Enabled = false; closing = false end
			end)
			tw:Play()
		end
		return { Open = open, Close = shut }
	end
end
