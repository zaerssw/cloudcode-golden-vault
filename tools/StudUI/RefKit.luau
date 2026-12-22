-- StudUI.RefKit: shared building blocks for windows copied 1:1 from reference screenshots (IndexUI, ShopUI).
-- Every number is in reference pixels (the HUD's 1013-tall screen), measured from the screenshots.
-- (in the game this required Shared.HudKit; HudKit returns this same StudUI table with UI.ICON filled in)
local K = require(script.Parent)

local R = {}
R.W, R.H = 858, 575 -- window, to the outside of the outline
R.BLACK, R.WHITE = Color3.new(0, 0, 0), Color3.new(1, 1, 1)
R.DARK = Color3.fromHex("1a1a1a")
R.FRED = Font.fromEnum(Enum.Font.FredokaOne)
R.MONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy)
R.ROBUX = utf8.char(0xE002)
R.SUNBURST = "rbxassetid://84262206339086"

local function hex(c) return typeof(c) == "Color3" and c or Color3.fromHex(c) end

-- ColorSequence from { {t, hex}, ... } or { hex, hex, ... }
function R.seq(list)
	if type(list[1]) == "table" then
		local k = {}
		for _, p in list do table.insert(k, ColorSequenceKeypoint.new(p[1], hex(p[2]))) end
		return ColorSequence.new(k)
	end
	return K.seq(list)
end

-- sticker text centred (AlignX 0.5), left (0) or right (1) on (x, y)
-- o: Font, Colour, Stroke, StrokeColour, Gradient (ColorSequence), W, H, Z, Rich, Wrap, ScaleX (x is a scale)
function R.text(parent: Instance, text: string, size: number, x: number, y: number, o)
	o = o or {}
	local ax = o.AlignX or 0.5
	local t = Instance.new("TextLabel")
	t.Name = o.Name or "Text"
	t.BackgroundTransparency = 1
	t.FontFace = o.Font or R.FRED
	t.Text = text
	t.TextSize = size
	t.TextColor3 = o.Colour and hex(o.Colour) or R.WHITE
	t.RichText = o.Rich == true
	t.TextWrapped = o.Wrap == true
	t.AnchorPoint = Vector2.new(ax, 0.5)
	t.Position = o.ScaleX and UDim2.new(x, 0, 0, y) or UDim2.fromOffset(x, y)
	t.Size = UDim2.fromOffset(o.W or 700, o.H or size + 14)
	t.TextXAlignment = ax == 0 and Enum.TextXAlignment.Left or (ax == 1 and Enum.TextXAlignment.Right or Enum.TextXAlignment.Center)
	t.ZIndex = o.Z or 10
	local s = Instance.new("UIStroke")
	s.Thickness = o.Stroke or math.max(2, math.floor(size / 12 + 0.5))
	s.Color = o.StrokeColour and hex(o.StrokeColour) or R.DARK
	s.LineJoinMode = Enum.LineJoinMode.Round
	s.Parent = t
	if o.Gradient then
		local g = Instance.new("UIGradient")
		g.Rotation = 90
		g.Color = o.Gradient
		g.Parent = t
	end
	t.Parent = parent
	return t
end

-- a studded slab: outline -> rim (top + sides) -> face (gradient + studs), with an optional band + lip along the bottom.
-- o: Name, X, Y, W, H, Outline (3), OutlineColour, Rim (3), RimTop, RimColour, Face (ColorSequence), Rotation (90),
--    Band, BandColour, Lip, LipColour, Radius, Studs (true), StudRows, Cell, StudAlpha, Z
function R.slab(parent: Instance, o)
	local t, r = o.Outline or 3, o.Rim or 3
	local rt = o.RimTop or r
	local band, lip = o.Band or 0, o.Lip or 0
	local z = o.Z or 3
	local rad = o.Radius or 0
	local outer = K.solid(parent, o.Name or "Slab", UDim2.fromOffset(o.X, o.Y), UDim2.fromOffset(o.W, o.H),
		o.OutlineColour and hex(o.OutlineColour) or R.BLACK, z)
	if rad > 0 then K.corner(outer, rad) end
	local rim = K.solid(outer, "Rim", UDim2.fromOffset(t, t), UDim2.new(1, -2 * t, 1, -2 * t), o.RimColour and hex(o.RimColour) or R.WHITE, z)
	if rad > 0 then K.corner(rim, math.max(0, rad - t)) end
	local lipF, bandF
	if lip > 0 then
		lipF = K.solid(rim, "Lip", UDim2.new(0, 0, 1, -lip), UDim2.new(1, 0, 0, lip), hex(o.LipColour or "000000"), z)
		if rad > 0 then K.corner(lipF, math.max(0, rad - t)) end
	end
	if band > 0 then
		bandF = K.solid(rim, "Band", UDim2.new(0, r, 1, -lip - band), UDim2.new(1, -2 * r, 0, band), hex(o.BandColour or "ffffff"), z)
	end
	local fh = o.H - 2 * t - rt - band - lip
	local face = K.solid(rim, "Face", UDim2.fromOffset(r, rt), UDim2.new(1, -2 * r, 0, fh), R.WHITE, z)
	if rad > 0 then K.corner(face, math.max(0, rad - t - r)) end
	face.ClipsDescendants = true
	local grad = K.gradientFill(face, o.Face or R.seq({ "ffffff", "cccccc" }), o.Rotation or 90)
	local studs
	if o.Studs ~= false then
		studs = K.fitStuds(face, { W = o.W - 2 * t - 2 * r, H = fh, Rows = o.StudRows, Cell = o.Cell, Alpha = o.StudAlpha or 0.5, ZIndex = z })
	end
	return { Frame = outer, Rim = rim, Face = face, Gradient = grad, Band = bandF, Lip = lipF, Studs = studs, FaceH = fh }
end

-- a soft line that fades in and out at the ends: dark / light / dark strips (each `strip` px)
function R.divider(parent: Instance, cx: number, y: number, w: number, fade: number, light, dark, strip: { number }?, z: number?)
	local s = strip or { 3, 3, 3 }
	local cols = { dark, light, dark }
	local yy = y
	for i = 1, 3 do
		if s[i] > 0 then
			local f = K.solid(parent, "Divider", UDim2.fromOffset(cx - w / 2, yy), UDim2.fromOffset(w, s[i]), hex(cols[i]), z or 4)
			local e = math.clamp(fade / w, 0.001, 0.49)
			local g = Instance.new("UIGradient")
			g.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(e, i == 2 and 0 or 0.25),
				NumberSequenceKeypoint.new(1 - e, i == 2 and 0 or 0.25), NumberSequenceKeypoint.new(1, 1),
			})
			g.Parent = f
		end
		yy += s[i]
	end
end

-- the window: StudUI's window, re-measured to the reference (taller title bar, 86x90 close tile, 5px inner edge).
-- bar = { Face = ColorSequence, Band = hex, Lip = hex }
-- size (optional) = { W, H } for a window that isn't the standard 858 x 575
function R.window(screen: ScreenGui, root: Instance, title: string, bar, size)
	local WW, WH = size and size.W or R.W, size and size.H or R.H
	local win = K.window(screen, root, { W = WW, H = WH, Title = title, TitleSize = 70, Bar = { Face = bar.Face, Band = bar.Band, Lip = bar.Lip, Side = "ffffff" } })
	local window, tb = win.Window, win.Bar
	tb.Size = UDim2.fromOffset(WW - 8, 113)
	for _, n in { "LeftRim", "RightRim" } do
		local f = tb:FindFirstChild(n)
		if f then f.Size = UDim2.new(0, 6, 0, 103) end
	end
	tb.Band.Position = UDim2.fromOffset(0, 103)
	tb.Lip.Position = UDim2.fromOffset(0, 108)
	window.HeaderLine.Position = UDim2.fromOffset(4, 117)
	local t = tb.Title :: TextLabel
	t.Position = UDim2.fromOffset(38, 4)
	t.Size = UDim2.new(1, -140, 0, 100)
	t.TextSize = 70
	t:FindFirstChildOfClass("UIStroke").Thickness = 6
	local edge = window.Panel:FindFirstChild("Edge") :: Frame
	edge.Position = UDim2.fromOffset(5, 5)
	edge.Size = UDim2.new(1, -10, 1, -10)
	edge:FindFirstChildOfClass("UIStroke").Thickness = 5
	-- close tile: 86 x 90 to the outside of a 4px outline, at (755, 13)
	local close = win.CloseTile
	close.AnchorPoint = Vector2.new(0.5, 0.5)
	close.Position = UDim2.fromOffset(WW - 103 + 43, 13 + 45)
	close.Size = UDim2.fromOffset(78, 82)
	close:FindFirstChildOfClass("UIStroke").Thickness = 4
	close.TopRim.Size = UDim2.new(1, 0, 0, 4)
	close.LeftRim.Position = UDim2.fromOffset(0, 4); close.LeftRim.Size = UDim2.new(0, 3, 1, -12)
	close.RightRim.Position = UDim2.new(1, -3, 0, 4); close.RightRim.Size = UDim2.new(0, 3, 1, -12)
	close.Band.Position = UDim2.new(0, 0, 1, -8); close.Band.Size = UDim2.new(1, 0, 0, 4)
	close.Lip.Position = UDim2.new(0, 0, 1, -4); close.Lip.Size = UDim2.new(1, 0, 0, 4)
	for _, c in close:GetChildren() do
		if c:IsA("TextLabel") then c.TextSize = 84; c.Size = UDim2.new(1, 0, 1, -8) end
	end
	return win
end

-- a viewport with a baddie model head to toe (pass known = false for a black silhouette)
local BODY = { "Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg" }
function R.portrait(parent: Instance, model: Instance?, pos: UDim2, size: UDim2, z: number): ViewportFrame
	local v = Instance.new("ViewportFrame")
	v.Name = "Portrait"
	v.BackgroundTransparency = 1
	v.Position = pos
	v.Size = size
	v.Ambient = Color3.fromRGB(190, 190, 190)
	v.LightColor = Color3.fromRGB(170, 170, 170)
	v.LightDirection = Vector3.new(-0.4, -0.6, 1)
	v.ZIndex = z
	v.Parent = parent
	if not (model and model:FindFirstChild("HumanoidRootPart")) then return v end
	local cam = Instance.new("Camera")
	cam.FieldOfView = 25
	cam.Parent = v
	v.CurrentCamera = cam
	local world = Instance.new("WorldModel")
	world.Parent = v
	local m = model:Clone()
	for _, x in m:GetDescendants() do
		if x:IsA("LuaSourceContainer") or x:IsA("ParticleEmitter") or x:IsA("BillboardGui") or x:IsA("Beam") or x:IsA("Trail") or x:IsA("Sound") then x:Destroy()
		elseif x:IsA("BasePart") then x.Anchored = true end
	end
	m.Parent = world
	local lo, hi = Vector3.new(1e9, 1e9, 1e9), Vector3.new(-1e9, -1e9, -1e9)
	for _, n in BODY do
		local p = m:FindFirstChild(n)
		if p and p:IsA("BasePart") then lo, hi = lo:Min(p.Position - p.Size / 2), hi:Max(p.Position + p.Size / 2) end
	end
	if lo.X > hi.X then
		local cf, sz = m:GetBoundingBox()
		lo, hi = cf.Position - sz / 2, cf.Position + sz / 2
	end
	local at, tall = (lo + hi) / 2, (hi.Y - lo.Y) * 1.08
	local look = m.HumanoidRootPart.CFrame.LookVector * Vector3.new(1, 0, 1)
	look = look.Magnitude > 0.01 and look.Unit or Vector3.new(0, 0, -1)
	cam.CFrame = CFrame.lookAt(at + (look + look:Cross(Vector3.yAxis) * 0.35).Unit * (tall / 2 / math.tan(math.rad(12.5))), at)
	return v
end

-- STUD UI pills for HUD notices (toasts, rare-spawn notes, the bottom-right status rows) -------------------------
-- The STUD UI slab (5px black outline, 4px light rim, gradient face with studs, dark lip) holding an icon and
-- white Montserrat Heavy text. Families follow the STUD UI skill's colour recipes.
local function hsl(h: number, s: number, l: number): Color3
	h = h % 360; s /= 100; l /= 100
	local a = s * math.min(l, 1 - l)
	local function f(n)
		local k = (n + h / 30) % 12
		return l - a * math.max(-1, math.min(k - 3, 9 - k, 1))
	end
	return Color3.new(f(0), f(8), f(4))
end
R.FAM = {
	dark = { Face = R.seq({ "1c1c1c", "262626" }), Rim = "4f534c", Lip = "1f1f1f" }, -- STUD darkBar (system)
	green = { Face = R.seq({ "68ff63", "0ed224" }), Rim = "a1ff81", Lip = "2b8e1a" },
	red = { Face = R.seq({ "ff6363", "df1212" }), Rim = "ff8181", Lip = "8e1a1a" },
	blue = { Face = R.seq({ "4772ff", "1009d5" }), Rim = "72b4ff", Lip = "1a248e" }, -- STUD blueBar
}
-- STUD barFamily from any colour's hue (top H,100,64 / bot H+8,92,44 / rim H-13,100,72 / base H+5,69,33)
function R.familyOf(c: Color3)
	local h = c:ToHSV() * 360
	return { Face = ColorSequence.new(hsl(h, 100, 64), hsl(h + 8, 92, 44)), Rim = hsl(h - 13, 100, 72), Lip = hsl(h + 5, 69, 33) }
end
local function col(v) return typeof(v) == "Color3" and v or Color3.fromHex(v) end

-- width of text in Montserrat Heavy at this size (reference px)
local TextService = game:GetService("TextService")
function R.textWidth(text: string, size: number, rich: boolean?): number
	local plain = rich and text:gsub("<[^>]+>", "") or text
	local p = Instance.new("GetTextBoundsParams")
	p.Text = plain
	p.Font = R.MONT
	p.Size = size
	p.Width = 4000
	local ok, v = pcall(TextService.GetTextBoundsAsync, TextService, p)
	return ok and v.X or #plain * size * 0.62
end

-- a pill: o = { Parent, W, H (54), Fam (R.FAM.*), Icon?, Text?, TextSize (26), Rich?, Z (5) }
-- returns { Frame (the outer, size W x H, position it yourself), Slab, Icon, Text, SetFam(fam), SetText(text) }
function R.hudPill(o)
	local H, W, z = o.H or 54, o.W or 300, o.Z or 5
	local holder = Instance.new("Frame")
	holder.Name = o.Name or "Pill"
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromOffset(W, H)
	holder.Parent = o.Parent
	local fam = o.Fam or R.FAM.dark
	local slab = R.slab(holder, { Name = "Slab", X = 0, Y = 0, W = W, H = H, Outline = 5, Rim = 4, RimColour = col(fam.Rim), Face = fam.Face,
		Lip = 6, LipColour = col(fam.Lip), Radius = 12, StudRows = 2, StudAlpha = 0.55, Z = z })
	local iconSize = H - 10
	local icon
	local textX = 18
	if o.Icon ~= false then
		icon = K.image(slab.Frame, o.Icon or "", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(14 + iconSize / 2, (H - 4) / 2),
			Size = UDim2.fromOffset(iconSize, iconSize), ZIndex = z + 4 })
		textX = 20 + iconSize
	end
	local text = R.text(slab.Frame, o.Text or "", o.TextSize or 26, textX, (H - 6) / 2, { AlignX = 0, Z = z + 5, Stroke = 4,
		W = W - textX - 14, H = H - 8, Font = R.MONT, Rich = o.Rich == true })
	local api = { Frame = holder, Slab = slab, Icon = icon, Text = text }
	function api.SetFam(f)
		slab.Gradient.Color = f.Face
		slab.Rim.BackgroundColor3 = col(f.Rim)
		if slab.Lip then slab.Lip.BackgroundColor3 = col(f.Lip) end
	end
	function api.SetText(t: string) text.Text = t end
	return api
end

return R
