-- StudUI.Slab: the chunky 3D slab — dark outline, darker lip under a gradient face with whole studs
-- and a light inner rim. Used for HUD buttons and tiles.
return function(UI)
	-- opts: Name, Size, Position, AnchorPoint, Top, Bottom, Lip (Color3s), Radius (12), LipHeight (7),
	--       Rim (defaults to a light Top), StudTile (fixed tile px), StudRows (fit exactly this many whole
	--       rows of studs, centred), Studs (false hides them), Shine (false: no sweeping band)
	-- returns holder, face (put labels / icons in the holder)
	function UI.slab(parent: Instance, opts): (Frame, Frame)
		local holder = Instance.new("Frame")
		holder.Name = opts.Name or "Slab"
		holder.BackgroundTransparency = 1
		holder.Size = opts.Size
		holder.Position = opts.Position or UDim2.new()
		holder.AnchorPoint = opts.AnchorPoint or Vector2.zero
		holder.Parent = parent
		local sc = Instance.new("UIScale")
		sc.Name = "Bounce"
		sc.Parent = holder
		local r = opts.Radius or 12
		local lip = Instance.new("Frame")
		lip.Name = "Lip"
		lip.Size = UDim2.fromScale(1, 1)
		lip.BackgroundColor3 = opts.Lip
		lip.BorderSizePixel = 0
		lip.Parent = holder
		UI.corner(lip, r)
		UI.stroke(lip, 4, UI.OUTLINE, true)
		local face = Instance.new("Frame")
		face.Name = "Face"
		face.Size = UDim2.new(1, 0, 1, -(opts.LipHeight or 7))
		face.BackgroundColor3 = Color3.new(1, 1, 1)
		face.BorderSizePixel = 0
		face.ClipsDescendants = true
		face.Parent = lip
		UI.corner(face, r)
		UI.gradient(face, opts.Top, opts.Bottom)
		local studs = Instance.new("ImageLabel")
		studs.Name = "Studs"
		studs.BackgroundTransparency = 1
		studs.Size = UDim2.fromScale(1, 1)
		studs.Image = UI.STUDS
		studs.ScaleType = Enum.ScaleType.Tile
		local tile = opts.StudTile or 137
		studs.TileSize = UDim2.fromOffset(tile, tile)
		-- default: whole rows of ~38px studs, centred, so no stud is cut off
		local rows = opts.StudRows
		if rows == nil and opts.StudTile == nil and opts.Size.X.Scale == 0 and opts.Size.Y.Scale == 0 then
			rows = math.max(2, math.floor((opts.Size.Y.Offset - (opts.LipHeight or 7)) / 38 + 0.5))
		end
		if rows then
			-- the texture is a 4x4 grid per tile: whole rows and columns that exactly fill the face
			local cols = math.max(1, math.floor(opts.Size.X.Offset / ((opts.Size.Y.Offset - (opts.LipHeight or 7)) / rows) + 0.5))
			studs.TileSize = UDim2.fromScale(4 / cols, 4 / rows)
		end
		studs.ImageTransparency = 0.3
		studs.Visible = opts.Studs ~= false
		studs.Parent = face
		local rim = Instance.new("Frame")
		rim.Name = "Rim"
		rim.BackgroundTransparency = 1
		rim.Size = UDim2.new(1, -6, 1, -6)
		rim.Position = UDim2.fromOffset(3, 3)
		rim.Parent = face
		UI.corner(rim, math.max(0, r - 3))
		UI.stroke(rim, 3, opts.Rim or (opts.Top :: Color3):Lerp(Color3.new(1, 1, 1), 0.5), true)
		if opts.Shine ~= false then UI.shine(face) end
		return holder, face
	end
end
