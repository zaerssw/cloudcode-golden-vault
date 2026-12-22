-- StudUI.Motion: making things feel alive — press feedback, hover moves, idle float / breathe, pop-in, shine.
local TweenService = game:GetService("TweenService")

return function(UI)
	-- one-off icon moves: "spin" (full turn), "wiggle", "bob" (hop up), "pop" (grow)
	local moving: { [GuiObject]: boolean } = {}
	function UI.iconMove(icon: GuiObject, kind: string)
		if moving[icon] then return end
		moving[icon] = true
		local base = icon.Rotation
		if kind == "spin" then
			local tw = TweenService:Create(icon, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Rotation = base + 360 })
			tw.Completed:Once(function() icon.Rotation = base; moving[icon] = nil end)
			tw:Play()
		elseif kind == "wiggle" then
			task.spawn(function()
				for _, r in { -14, 12, -8, 5, 0 } do
					TweenService:Create(icon, TweenInfo.new(0.07, Enum.EasingStyle.Sine), { Rotation = base + r }):Play()
					task.wait(0.07)
				end
				icon.Rotation = base
				moving[icon] = nil
			end)
		elseif kind == "bob" then
			local p = icon.Position
			local up = TweenService:Create(icon, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = p - UDim2.fromOffset(0, 8) })
			up.Completed:Once(function()
				local down = TweenService:Create(icon, TweenInfo.new(0.3, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), { Position = p })
				down.Completed:Once(function() moving[icon] = nil end)
				down:Play()
			end)
			up:Play()
		else -- "pop"
			local sc = icon:FindFirstChild("IconPop") :: UIScale?
			if not sc then
				sc = Instance.new("UIScale")
				sc.Name = "IconPop"
				sc.Parent = icon
			end
			local s = sc :: UIScale
			local grow = TweenService:Create(s, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { Scale = 1.18 })
			grow.Completed:Once(function()
				local back = TweenService:Create(s, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Scale = 1 })
				back.Completed:Once(function() moving[icon] = nil end)
				back:Play()
			end)
			grow:Play()
		end
	end

	-- makes any GuiObject a button: an invisible hit area on top, hover grow + sound, press squash + click.
	-- opts.Icon + opts.Hover ("spin" / "wiggle" / "bob" / "pop") move an icon on hover.
	function UI.press(holder: GuiObject, onClick: () -> (), opts: { Icon: GuiObject?, Hover: string? }?): TextButton
		local b = Instance.new("TextButton")
		b.Name = "Hit"
		b.BackgroundTransparency = 1
		b.Text = ""
		b.Size = UDim2.fromScale(1, 1)
		b.ZIndex = 50
		b.Parent = holder
		UI.centre(holder) -- hover / click scale from the middle
		local sc = holder:FindFirstChild("Bounce") :: UIScale?
		if not sc then
			sc = Instance.new("UIScale")
			sc.Name = "Bounce"
			sc.Parent = holder
		end
		local s = sc :: UIScale
		local icon = opts and opts.Icon
		local hover = opts and opts.Hover
		local hovering = false
		b.MouseEnter:Connect(function()
			hovering = true
			UI.sound("Hover")
			TweenService:Create(s, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.08 }):Play()
			if icon and hover then UI.iconMove(icon, hover) end
		end)
		b.MouseLeave:Connect(function()
			hovering = false
			TweenService:Create(s, TweenInfo.new(0.12), { Scale = 1 }):Play()
		end)
		b.Activated:Connect(function()
			UI.sound("Click")
			local squash = TweenService:Create(s, TweenInfo.new(0.06, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0.9 })
			squash.Completed:Once(function()
				TweenService:Create(s, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = hovering and 1.08 or 1 }):Play()
			end)
			squash:Play()
			onClick()
		end)
		return b
	end

	-- ONE shared animation loop for all idle motion (float / sway / wobble / count-up). It only touches
	-- things whose ScreenGui is enabled, so closed windows and hidden UI cost nothing.
	local RunService = game:GetService("RunService")
	local floats = {} -- holder -> { sc, sway, period, phase, gui (ScreenGui/SurfaceGui, found lazily) }
	local tickers = {} -- fn(now) -> keep? (count-up and other short animations)
	local function guiOf(g: Instance): LayerCollector?
		return g:FindFirstAncestorWhichIsA("LayerCollector")
	end
	local started = false
	local function start()
		if started then return end
		started = true
		RunService.Heartbeat:Connect(function()
			local now = os.clock()
			for holder, f in floats do
				if not holder.Parent then
					floats[holder] = nil
				else
					f.gui = f.gui or guiOf(holder)
					if f.gui and f.gui.Enabled and holder.Visible then
						local t = now + f.phase
						local wobble = holder:GetAttribute("Wobble") == true
						local rot = wobble and math.sin(t * math.pi * 2) * 7 or math.sin(t * math.pi * 2 / f.period) * f.sway
						holder.Rotation = rot
						f.sc.Scale = 1 + 0.025 * (1 + math.sin(t * math.pi * 3 / f.period))
					end
				end
			end
			for i = #tickers, 1, -1 do
				if not tickers[i](now) then table.remove(tickers, i) end
			end
		end)
	end
	UI._addTicker = function(fn) start(); table.insert(tickers, fn) end

	-- gives a GuiObject gentle idle life: a slow sway and a soft breathe (random start, so a row never moves
	-- in sync). Rotation + scale rather than moving it up and down, because Roblox snaps positions to whole
	-- pixels and a small bob looks stuttery. Set the holder's "Wobble" attribute to true for a faster,
	-- bigger wiggle (claimable rewards). The object is wrapped in a holder that does the motion (returned).
	-- amp: sway in degrees (default 4; 0 = breathe only, for art inside a clipping frame, because a rotated
	-- child is not clipped), period: seconds per cycle (default 2.4)
	function UI.float(g: GuiObject, amp: number?, period: number?): Frame
		local holder = Instance.new("Frame")
		holder.Name = g.Name .. "Float"
		holder.BackgroundTransparency = 1
		holder.Size = g.Size
		holder.Position = g.Position
		holder.AnchorPoint = g.AnchorPoint
		holder.ZIndex = g.ZIndex
		holder.Parent = g.Parent
		UI.centre(holder)
		g.Parent = holder
		g.AnchorPoint = Vector2.new(0.5, 0.5)
		g.Position = UDim2.fromScale(0.5, 0.5)
		g.Size = UDim2.fromScale(1, 1)
		local sc = Instance.new("UIScale")
		sc.Name = "FloatScale"
		sc.Parent = holder
		floats[holder] = { sc = sc, sway = math.clamp(amp or 4, 0, 8), period = period or 2.4, phase = math.random() * 10 }
		start()
		return holder
	end

	-- endless soft "breathing" scale (adds its own UIScale; don't use on something that already has one)
	function UI.breathe(g: GuiObject, to: number?, period: number?): UIScale
		local sc = Instance.new("UIScale")
		sc.Name = "Breathe"
		sc.Parent = g
		TweenService:Create(sc, TweenInfo.new((period or 1.4) / 2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{ Scale = to or 1.06 }):Play()
		return sc
	end

	-- staggered pop-in: everything under `root` with a "PopIn" attribute (its order) springs in from 0
	function UI.popIn(root: Instance)
		for _, d in root:GetDescendants() do
			local n = d:GetAttribute("PopIn")
			if n and d:IsA("GuiObject") then
				local sc = d:FindFirstChild("Bounce") or d:FindFirstChildOfClass("UIScale")
				if not sc then
					sc = Instance.new("UIScale")
					sc.Name = "Bounce"
					sc.Parent = d
				end
				local s = sc :: UIScale
				s.Scale = 0
				task.delay(0.08 + n * 0.035, function()
					TweenService:Create(s, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
				end)
			end
		end
	end

	-- a soft white band that sweeps across a face. Every shine runs on ONE shared clock, so all of them
	-- (HUD buttons, tiles, window headers) sweep at exactly the same moment.
	-- a normal (strong) table: Luau drops Roblox instances from weak tables when their Lua wrapper is
	-- collected, which silently emptied the list. Destroyed shines are removed below instead.
	local shines: { [UIGradient]: boolean } = {}
	local SHINE_EVERY, SHINE_TIME = 5, 0.8
	task.spawn(function()
		while true do
			task.wait(SHINE_EVERY)
			for g in shines do
				if g.Parent then
					g.Offset = Vector2.new(-1, 0)
					TweenService:Create(g, TweenInfo.new(SHINE_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
						{ Offset = Vector2.new(1, 0) }):Play()
				else
					shines[g] = nil
				end
			end
		end
	end)
	-- width: half-width of the band as a fraction of the face (default 0.08; window headers use 0.2)
	function UI.shine(face: GuiObject, z: number?, width: number?): Frame
		local wdt = math.clamp(width or 0.08, 0.02, 0.45)
		local band = Instance.new("Frame")
		band.Name = "Shine"
		band.BackgroundColor3 = Color3.new(1, 1, 1)
		band.BorderSizePixel = 0
		band.Size = UDim2.fromScale(1, 1)
		band.ZIndex = z or 2
		band.Parent = face
		local g = Instance.new("UIGradient")
		g.Rotation = 20
		g.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5 - wdt, 1), NumberSequenceKeypoint.new(0.5 - wdt * 0.4, 0.62),
			NumberSequenceKeypoint.new(0.5, 0.42), NumberSequenceKeypoint.new(0.5 + wdt * 0.4, 0.62), NumberSequenceKeypoint.new(0.5 + wdt, 1),
			NumberSequenceKeypoint.new(1, 1),
		})
		g.Offset = Vector2.new(-1, 0)
		g.Parent = band
		shines[g] = true
		return band
	end
end
