--!nonstrict
-- StudSlabUI: the slab-style STUD UI from the snowball game (chunky 3D slabs with black outlines, a dark lip,
-- gradient faces with a light inner rim, white Montserrat Black sticker text), ported for windows that use
-- that look (Height Boosters). Same pieces and measurements; the faint checkerboard on every face is
-- replaced by this game's stud texture (StudUI.STUDS).
--
-- All sizes are reference pixels. Set StudSlabUI.S (scale) before building a group; everything is
-- multiplied by it at build time (no UIScale, so strokes stay exact).
local TweenService = game:GetService("TweenService")

local StudUI = {}
StudUI.S = 0.5

StudUI.Assets = {
	Studs = "rbxassetid://99680301410340",          -- this game's stud tile (4x4 studs per tile), same as StudUI.STUDS
	Lines = "rbxassetid://116627872389212",         -- diagonal light beams (cards)
	Coin = "rbxassetid://83300509409790",
}
StudUI.Icons = {
	Rebirth = "rbxassetid://99786897251076",
	Lock = "rbxassetid://117555337200722",
	Cash = "rbxassetid://105659628615758",
	Check = "rbxassetid://91379653609257",
	Height = "rbxassetid://107783891199377",
}

StudUI.Font = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy) -- Montserrat Black
local BLACK = Color3.new(0, 0, 0)
local WHITE = Color3.new(1, 1, 1)

---------------------------------------------------------------- colour
local function fam(top, bot, rim, base)
	return {Top = Color3.fromHex(top), Bot = Color3.fromHex(bot), Rim = Color3.fromHex(rim), Base = base and Color3.fromHex(base) or nil}
end
StudUI.FAM = {
	greenBar = fam("#66FF47", "#32D509", "#A8FF72", "#2D8E1A"),
	blueBar = fam("#4772FF", "#1009D5", "#72B4FF", "#1A248E"),
	green = fam("#68FF63", "#0ED224", "#A1FF81", "#2B8E1A"),
	red = fam("#FF6363", "#DF1212", "#FF8181", "#8E1A1A"),
	gold = fam("#FFE243", "#FF9F15", "#FFE451", "#E87400"),
	yellowCard = fam("#FFD659", "#FFBF00", "#FFFB81"),
	darkBar = fam("#1C1C1C", "#262626", "#4F534C", "#1F1F1F"),
	steelCard = fam("#363636", "#AFB4B7", "#FFFFFF"),
}
StudUI.hexFamily = fam

local function hsl(h: number, s: number, l: number): Color3
	h = h % 360; s /= 100; l /= 100
	local a = s * math.min(l, 1 - l)
	local function f(n)
		local k = (n + h / 30) % 12
		return l - a * math.max(-1, math.min(k - 3, 9 - k, 1))
	end
	return Color3.new(f(0), f(8), f(4))
end
StudUI.hsl = hsl
function StudUI.family(h: number, warm: boolean?)
	if warm == nil then warm = h >= 25 and h <= 60 end
	if warm then
		return {Top = hsl(h + 16, 100, 63), Bot = hsl(h, 100, 54), Rim = hsl(h + 16, 100, 66), Base = hsl(h - 5, 100, 45)}
	end
	return {Top = hsl(h, 100, 68), Bot = hsl(h, 88, 46), Rim = hsl(h, 100, 75), Base = hsl(h, 69, 33)}
end
function StudUI.cardFamily(h: number)
	return {Top = hsl(h, 100, 67), Bot = hsl(h, 100, 50), Rim = hsl(h, 100, 75)}
end
function StudUI.barFamily(h: number)
	return {Top = hsl(h, 100, 64), Bot = hsl(h + 8, 92, 44), Rim = hsl(h - 13, 100, 72), Base = hsl(h + 5, 69, 33)}
end
StudUI.BAR = {
	green = StudUI.FAM.greenBar, blue = StudUI.FAM.blueBar, red = StudUI.barFamily(355), orange = StudUI.barFamily(25),
	yellow = StudUI.barFamily(48), teal = StudUI.barFamily(175), purple = StudUI.barFamily(275), pink = StudUI.barFamily(320),
	dark = StudUI.FAM.darkBar,
}

---------------------------------------------------------------- primitives
local function px(v: number): number
	return v * StudUI.S
end
StudUI.px = px

local function new(class: string, props, parent: Instance?): any
	local i = Instance.new(class)
	for k, v in props do
		(i :: any)[k] = v
	end
	i.Parent = parent
	return i
end
StudUI.new = new

local function corner(inst: Instance, r: number)
	if r > 0 then
		new("UICorner", {CornerRadius = UDim.new(0, px(r))}, inst)
	end
end

local function box(parent, name, x, y, w, h, color, r)
	local f = new("Frame", {
		Name = name, BorderSizePixel = 0, BackgroundColor3 = color or WHITE,
		Position = UDim2.fromOffset(px(x), px(y)), Size = UDim2.fromOffset(px(w), px(h)),
	}, parent)
	corner(f, r or 0)
	return f
end

-- o: Tile (tile size, design px) | Crop | Fit | (default Stretch); Transparency; Radius
local function image(parent, name, x, y, w, h, img, o)
	o = o or {}
	local scale = if o.Tile then Enum.ScaleType.Tile elseif o.Crop then Enum.ScaleType.Crop elseif o.Fit then Enum.ScaleType.Fit else Enum.ScaleType.Stretch
	local i = new("ImageLabel", {
		Name = name, BackgroundTransparency = 1, Image = img, ScaleType = scale,
		ImageTransparency = o.Transparency or 0,
		Position = UDim2.fromOffset(px(x), px(y)), Size = UDim2.fromOffset(px(w), px(h)),
	}, parent)
	if o.Tile then
		local t = math.max(2, math.round(px(o.Tile)))
		i.TileSize = UDim2.fromOffset(t, t)
	end
	corner(i, o.Radius or 0)
	return i
end
StudUI.image = image

-- Gradient face with a 4px light rim (the rim is the frame colour showing around an inset gradient frame)
local function face(parent, name, x, y, w, h, f, r)
	local rim = box(parent, name, x, y, w, h, f.Rim, r)
	local inner = box(rim, "Gradient", 4, 4, w - 8, h - 8, WHITE, if r > 0 then math.max(r - 4, 0) else 0)
	local grad = new("UIGradient", {Rotation = 90, Color = ColorSequence.new(f.Top, f.Bot)}, inner)
	return rim, grad
end

-- The face pattern: studs laid over the colour (the snowball game used a flat checkerboard here).
-- STUD_TILE = one tile (4x4 studs) in design px; STUD_ALPHA = ImageTransparency (higher = fainter).
StudUI.STUD_TILE = 190
StudUI.STUD_ALPHA = 0.5
local function studs(parent, name, x, y, w, h, r, alpha)
	return image(parent, name, x, y, w, h, StudUI.Assets.Studs, {Tile = StudUI.STUD_TILE, Radius = r, Transparency = alpha or StudUI.STUD_ALPHA})
end
StudUI.studs = studs

---------------------------------------------------------------- sticker text
-- White Montserrat Black with a black stroke and a hard drop shadow.
-- o: Text, X, Y, W, H (box; H = font size), Align, Stroke (5), Shadow (4; 0 = none), Color, ColorBot, Name,
--    Position/AnchorPoint/SizeUDim
function StudUI.Text(parent, o)
	local holder = new("Frame", {
		Name = o.Name or "Label", BackgroundTransparency = 1,
		Position = o.Position or UDim2.fromOffset(px(o.X or 0), px(o.Y or 0)),
		Size = o.SizeUDim or UDim2.fromOffset(px(o.W or 100), px(o.H or 55)),
		AnchorPoint = o.AnchorPoint or Vector2.zero,
	}, parent)
	local align = Enum.TextXAlignment[o.Align or "Center"]
	local labels = {}
	local function mk(name, color, dy)
		local t = new("TextLabel", {
			Name = name, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(0, px(dy)),
			FontFace = StudUI.Font, Text = o.Text or "", TextColor3 = color, TextScaled = true,
			TextXAlignment = align, TextYAlignment = Enum.TextYAlignment.Center,
		}, holder)
		new("UIStroke", {Thickness = math.max(1, px(o.Stroke or 5)), Color = BLACK, LineJoinMode = Enum.LineJoinMode.Round}, t)
		table.insert(labels, t)
		return t
	end
	local shadow = if o.Shadow == nil then 4 else o.Shadow
	if shadow > 0 then
		mk("Shadow", BLACK, shadow)
	end
	local main = mk("Text", if o.ColorBot then WHITE else (o.Color or WHITE), 0)
	if o.ColorBot then
		new("UIGradient", {Rotation = 90, Color = ColorSequence.new(o.Color or WHITE, o.ColorBot)}, main)
	end
	local handle = {Holder = holder, Main = main}
	function handle:SetText(s: string)
		for _, l in labels do
			l.Text = if l ~= main and main.RichText then (s:gsub("<[^>]+>", "")) else s
		end
	end
	function handle:SetColor(c: Color3)
		main.TextColor3 = c
	end
	return handle
end

-- Card-face copy: stroke 4 (titles) or 3 (copy), no shadow
function StudUI.CardText(parent, o)
	o.Shadow = 0
	o.Stroke = o.Stroke or (if (o.H or 64) >= 50 then 4 else 3)
	return StudUI.Text(parent, o)
end

---------------------------------------------------------------- slab (every chunky piece)
-- o: Kind "button" | "bar" | "close" | "tile"; W, H; Fam; Radius; Text; TextSize; TextAlign; TextX; TextW; TextMargin;
--    Icon; IconSize; Button; Position; AnchorPoint; Name
function StudUI.Slab(parent, o)
	local kind = o.Kind or "button"
	local w, h, R = o.W, o.H, o.Radius or 0
	local root = new(if o.Button then "TextButton" else "Frame", {
		Name = o.Name or "Slab", BackgroundTransparency = 1,
		Size = UDim2.fromOffset(px(w), px(h)), Position = o.Position or UDim2.new(), AnchorPoint = o.AnchorPoint or Vector2.zero,
	}, parent)
	if o.Button then
		root.Text = ""
		root.AutoButtonColor = false
	end
	local faceH = if kind == "close" then h * 105 / 113 else h * 14 / 15
	local baseY = if kind == "bar" then h * 0.1212 elseif kind == "close" then h * 10 / 113 elseif kind == "tile" then faceH else h * 0.0933
	box(root, "Outline_Frame", -5, -5, w + 10, h + 10, BLACK, if R > 0 then R + 5 else 0)
	local base = box(root, "AltFrame_Frame", 0, baseY, w, h - baseY, o.Fam.Base, R)
	local rim, grad = face(root, "MainFrame_Frame", 0, 0, w, faceH, o.Fam, R)
	studs(root, "Studs_ImageLabel", 4, 4, w - 8, faceH - 8, math.max(R - 4, 0))
	local icon
	if o.Icon then
		local s = o.IconSize or (w - 6)
		icon = image(root, "Icon_ImageLabel", (w - s) / 2, -5, s, s, o.Icon, {Fit = true})
	end
	local label
	if o.Text then
		local size = o.TextSize or ({bar = 80, button = 55, tile = 30, close = 80})[kind]
		if kind == "tile" then
			label = StudUI.Text(root, {Name = "Label_TextBox", Text = o.Text, X = 11, Y = faceH - 41.6 + size * 0.1, W = w - 22, H = size})
		elseif o.TextAlign == "Left" then
			local x = o.TextX or 26
			label = StudUI.Text(root, {Name = "Label_TextBox", Text = o.Text, X = x, Y = (faceH - size) / 2 + 1, W = o.TextW or (w - x - 20), H = size, Align = "Left"})
		else
			local m = o.TextMargin or (if kind == "close" then 23 else math.round(w * 0.13))
			label = StudUI.Text(root, {Name = "Label_TextBox", Text = o.Text, X = m, Y = (faceH - size) / 2 + 1, W = w - 2 * m + 1, H = size})
		end
	end
	local handle = {Root = root, Base = base, Rim = rim, Grad = grad, Icon = icon, Label = label}
	function handle:SetFamily(f)
		if f.Base then base.BackgroundColor3 = f.Base end
		rim.BackgroundColor3 = f.Rim
		grad.Color = ColorSequence.new(f.Top, f.Bot)
	end
	function handle:SetText(s: string)
		if label then label:SetText(s) end
	end
	if o.Button then
		StudUI.Press(root)
	end
	return handle
end

-- Squish on press
function StudUI.Press(button: GuiButton)
	local sc = new("UIScale", {Name = "PressScale"}, button)
	local info = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	button.MouseButton1Down:Connect(function()
		TweenService:Create(sc, info, {Scale = 0.93}):Play()
	end)
	local function up()
		TweenService:Create(sc, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
	end
	button.MouseButton1Up:Connect(up)
	button.MouseLeave:Connect(up)
end

---------------------------------------------------------------- card (flat, no lip, rounded 24)
-- o: W, H, Fam, Radius (24), Position, AnchorPoint, Name
function StudUI.Card(parent, o)
	local w, h, R = o.W, o.H, o.Radius or 24
	local f = o.Fam or StudUI.FAM.yellowCard
	local root = new("Frame", {
		Name = o.Name or "Card", BackgroundTransparency = 1,
		Size = UDim2.fromOffset(px(w), px(h)), Position = o.Position or UDim2.new(), AnchorPoint = o.AnchorPoint or Vector2.zero,
	}, parent)
	box(root, "Outline_Frame", -5, -5, w + 10, h + 10, BLACK, R + 5)
	local rim, grad = face(root, "Rectangle7_Frame", 0, 0, w, h, f, R)
	studs(root, "Studs_ImageLabel", 4, 4, w - 8, h - 8, math.max(R - 4, 0))
	image(root, "Lines_ImageLabel", 0, 0, w, h, StudUI.Assets.Lines, {Crop = true, Transparency = 0.45, Radius = R})
	local content = new("CanvasGroup", {Name = "Content_CanvasGroup", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1)}, root)
	corner(content, R)
	local handle = {Root = root, Content = content, Rim = rim, Grad = grad}
	function handle:SetFamily(nf)
		rim.BackgroundColor3 = nf.Rim
		grad.Color = ColorSequence.new(nf.Top, nf.Bot)
	end
	return handle
end

-- Hero art: the front image plus a concentric 1.349x echo at 28% opacity behind it, clipped by the card
function StudUI.Hero(cardHandle, img: string, cx: number, cy: number, w: number, h: number)
	local c = cardHandle.Content
	local ew, eh = w * 1.349, h * 1.349
	image(c, "HeroEcho_ImageLabel", cx - ew / 2, cy - eh / 2, ew, eh, img, {Fit = true, Transparency = 0.72})
	return image(c, "Hero_ImageLabel", cx - w / 2, cy - h / 2, w, h, img, {Fit = true})
end

---------------------------------------------------------------- window
-- Title bar (w-112) + 5px seam + 107x113 red close tile; 50% black panel 8px below.
-- o: W, H, Title, Fam (bar colour), Icon, Position, AnchorPoint, Name, Visible
function StudUI.Window(parent, o)
	local w, h = o.W, o.H
	local root = new("Frame", {
		Name = o.Name or "Window", BackgroundTransparency = 1, Visible = o.Visible ~= false,
		Size = UDim2.fromOffset(px(w), px(h)), Position = o.Position or UDim2.new(), AnchorPoint = o.AnchorPoint or Vector2.zero,
	}, parent)
	local panel = box(root, "Panel", 0, 121, w, h - 121, BLACK)
	panel.BackgroundTransparency = 0.5
	new("UIStroke", {Thickness = px(5), Color = BLACK, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, panel)
	local bar = StudUI.Slab(root, {
		Name = "Header", Kind = "bar", W = w - 112, H = 113, Fam = o.Fam or StudUI.FAM.greenBar,
		Text = o.Title, TextAlign = "Left", TextX = if o.Icon then 115 else 26,
	})
	if o.Icon then
		image(bar.Root, "BarIcon", 11, 4, 93, 93, o.Icon, {Fit = true})
	end
	local close = StudUI.Slab(root, {
		Name = "Close", Kind = "close", W = 107, H = 113, Fam = StudUI.FAM.red, Text = "X", Button = true,
		Position = UDim2.fromOffset(px(w - 107), 0),
	})
	local content = new("Frame", {
		Name = "Content", BackgroundTransparency = 1,
		Position = UDim2.fromOffset(px(11), px(121 + 16)), Size = UDim2.fromOffset(px(w - 23), px(h - 121 - 32)),
	}, root)
	return {Root = root, Bar = bar, Close = close, Panel = panel, Content = content, InnerW = w - 23}
end

function StudUI.WindowHeightFor(contentH: number): number
	return 113 + 8 + 16 + contentH + 16
end
StudUI.GAP = 16

---------------------------------------------------------------- price tag
-- Green 243x75 button slab, 50px icon at (32, 9), value at x 106. No icon -> centred text.
function StudUI.PriceTag(parent, o)
	local tag = StudUI.Slab(parent, {
		Name = o.Name or "PriceTag", Kind = "button", W = o.W or 243, H = 75, Fam = o.Fam or StudUI.FAM.green,
		Text = o.Text or "", TextAlign = if o.Icon then "Left" else nil, TextX = if o.Icon then 106 else nil,
		Button = o.Button, Position = o.Position, AnchorPoint = o.AnchorPoint,
	})
	if o.Icon then
		tag.Icon = image(tag.Root, "TagIcon", 32, 9, 50, 50, o.Icon, {Fit = true})
	end
	return tag
end

---------------------------------------------------------------- flat cell (leaderboard rows)
-- Flat cell: thin black outline, gradient face, studs over it. No lip, no rim.
-- o: W, H, Fam, Radius (10), Outline (4; 0 = none), Text, TextSize, Position, AnchorPoint, Name
function StudUI.FlatCell(parent, o)
	local w, h, R = o.W, o.H, o.Radius or 10
	local ol = if o.Outline == nil then 4 else o.Outline
	local root = new("Frame", {
		Name = o.Name or "Cell", BackgroundTransparency = 1,
		Size = UDim2.fromOffset(px(w), px(h)), Position = o.Position or UDim2.new(), AnchorPoint = o.AnchorPoint or Vector2.zero,
	}, parent)
	local outline
	if ol > 0 then
		outline = box(root, "Outline_Frame", -ol, -ol, w + 2 * ol, h + 2 * ol, BLACK, R + ol)
	end
	local faceF = box(root, "Face_Frame", 0, 0, w, h, WHITE, R)
	local grad = new("UIGradient", {Rotation = 90, Color = ColorSequence.new(o.Fam.Top, o.Fam.Bot)}, faceF)
	studs(root, "Studs_ImageLabel", 0, 0, w, h, R)
	local label
	if o.Text then
		local size = o.TextSize or 40
		label = StudUI.Text(root, {Name = "Label_TextBox", Text = o.Text, X = 8, Y = (h - size) / 2, W = w - 16, H = size, Stroke = 4, Shadow = 3})
	end
	local handle = {Root = root, Grad = grad, Outline = outline, Label = label}
	function handle:SetFamily(f)
		grad.Color = ColorSequence.new(f.Top, f.Bot)
	end
	function handle:SetOutline(c: Color3)
		if outline then outline.BackgroundColor3 = c end
	end
	function handle:SetText(s: string)
		if label then label:SetText(s) end
	end
	return handle
end

return StudUI
