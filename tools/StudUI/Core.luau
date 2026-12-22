-- StudUI.Core: building blocks — the scaled root, sticker text, images, flat frames, strokes.
return function(UI)
	-- a frame that always covers the screen in reference pixels (UI.REF_HEIGHT tall), scaled to the real screen.
	-- Lay everything out in reference pixels inside it.
	function UI.root(screen: ScreenGui): Frame
		screen.IgnoreGuiInset = true
		local root = Instance.new("Frame")
		root.Name = "Root"
		root.BackgroundTransparency = 1
		root.Parent = screen
		local scale = Instance.new("UIScale")
		scale.Parent = root
		local function fit()
			local vp = screen.AbsoluteSize
			if vp.Y <= 0 then return end
			local s = math.clamp(vp.Y / UI.REF_HEIGHT, 0.4, 1.6)
			scale.Scale = s
			root.Size = UDim2.fromOffset(vp.X / s, vp.Y / s)
		end
		screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
		fit()
		return root
	end

	-- screen (absolute) position -> reference pixels inside a UI.root frame
	function UI.toRoot(root: GuiObject, abs: Vector2): Vector2
		local sc = root:FindFirstChildOfClass("UIScale")
		return (abs - root.AbsolutePosition) / (sc and sc.Scale or 1)
	end

	function UI.gradient(parent: Instance, top: Color3, bottom: Color3, rotation: number?): UIGradient
		local g = Instance.new("UIGradient")
		g.Rotation = rotation or 90
		g.Color = ColorSequence.new(top, bottom)
		g.Parent = parent
		return g
	end

	function UI.stroke(parent: Instance, thickness: number, color: Color3?, border: boolean?): UIStroke
		local s = Instance.new("UIStroke")
		s.Thickness = thickness
		s.Color = color or UI.OUTLINE
		s.LineJoinMode = Enum.LineJoinMode.Round
		if border then s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border end
		s.Parent = parent
		return s
	end

	function UI.corner(parent: Instance, r: number): UICorner
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, r)
		c.Parent = parent
		return c
	end

	-- outlined sticker text. props are TextLabel properties, plus Stroke = outline thickness.
	function UI.text(parent: Instance, text: string, size: number, props: { [string]: any }?): TextLabel
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.FontFace = UI.FONT
		t.Text = text
		t.TextSize = size
		t.TextColor3 = Color3.new(1, 1, 1)
		t.Size = UDim2.fromScale(1, 1)
		local strokeW = math.max(2, math.floor(size / 16 + 0.5))
		for k, v in props or {} do
			if k == "Stroke" then strokeW = v else (t :: any)[k] = v end
		end
		UI.stroke(t, strokeW)
		t.Parent = parent
		return t
	end

	-- sticker text centred on (cx, cy). opts: W (shrink the text size until it fits this width),
	-- Colour, Stroke, Rich (RichText)
	function UI.label(parent: Instance, text: string, size: number, cx: number, cy: number, z: number?, opts)
		opts = opts or {}
		local t = UI.text(parent, text, size, {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(cx, cy), Size = UDim2.fromOffset(opts.W or 520, size + 10),
			ZIndex = z or 5, Stroke = opts.Stroke or 3, TextColor3 = opts.Colour or Color3.new(1, 1, 1), RichText = opts.Rich or false,
		})
		;(t:FindFirstChildOfClass("UIStroke") :: UIStroke).Color = UI.DARK
		if opts.W then
			local TextService = game:GetService("TextService")
			local fit = size
			while fit > 10 and TextService:GetTextSize(text, fit, Enum.Font.FredokaOne, Vector2.new(1e4, 1e4)).X > opts.W do fit -= 1 end
			t.TextSize = fit
			local st = t:FindFirstChildOfClass("UIStroke")
			if st then st.Thickness = math.max(2, math.min(st.Thickness, math.floor(fit / 11 + 0.5))) end
		end
		return t
	end

	function UI.image(parent: Instance, image: string, props: { [string]: any }?): ImageLabel
		local i = Instance.new("ImageLabel")
		i.BackgroundTransparency = 1
		i.Image = image
		i.ScaleType = Enum.ScaleType.Fit
		for k, v in props or {} do (i :: any)[k] = v end
		i.Parent = parent
		return i
	end

	-- Studs that always line up: a whole number of rows and columns stretched to exactly fill the area, so none is
	-- ever cut off and the margins are the same all round (the texture is a 4x4 grid with each stud centred in its
	-- cell). Tiles are sized in scale, so they stay exact at every screen size.
	-- opts: W, H (the area in reference px; default the parent's own size), Top / Bottom (px left out, e.g. a rim or
	--       lip), Cell (about how big a stud's cell is, 26), Rows (exact number of rows), Alpha (0.45), ZIndex
	function UI.fitStuds(parent: GuiObject, o: { [string]: any }?): ImageLabel
		local opts = o or {}
		local top, bottom = opts.Top or 0, opts.Bottom or 0
		local w = opts.W or parent.Size.X.Offset
		local h = (opts.H or parent.Size.Y.Offset) - top - bottom
		local rows = opts.Rows or math.max(1, math.floor(h / (opts.Cell or 26) + 0.5))
		local cols = math.max(1, math.floor(w / (h / rows) + 0.5))
		return UI.image(parent, UI.STUDS, {
			Name = "Studs", ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromScale(4 / cols, 4 / rows),
			Position = UDim2.fromOffset(0, top), Size = UDim2.new(1, 0, 1, -top - bottom),
			ImageTransparency = opts.Alpha or 0.45, ZIndex = opts.ZIndex or 1,
		})
	end

	-- plain coloured frame
	function UI.solid(parent: Instance, name: string, pos: UDim2, size: UDim2, colour: Color3, z: number?): Frame
		local f = Instance.new("Frame")
		f.Name = name
		f.BorderSizePixel = 0
		f.BackgroundColor3 = colour
		f.Position = pos
		f.Size = size
		f.ZIndex = z or 1
		f.Parent = parent
		return f
	end

	-- re-anchor a GuiObject on its centre without moving it, so a UIScale grows / shrinks it evenly
	function UI.centre(g: GuiObject)
		local ap = g.AnchorPoint
		if ap.X == 0.5 and ap.Y == 0.5 then return end
		local s, p = g.Size, g.Position
		g.AnchorPoint = Vector2.new(0.5, 0.5)
		g.Position = UDim2.new(
			p.X.Scale + s.X.Scale * (0.5 - ap.X), p.X.Offset + s.X.Offset * (0.5 - ap.X),
			p.Y.Scale + s.Y.Scale * (0.5 - ap.Y), p.Y.Offset + s.Y.Offset * (0.5 - ap.Y)
		)
	end
end
