-- StudUI.Effects: floating "+amount" text, sparkles and fly-to-stat popups. (No confetti, by design.)
local TweenService = game:GetService("TweenService")

return function(UI)
	-- sticker text that pops up at (x, y), rises and fades (e.g. "+$1,000")
	function UI.popText(parent: Instance, text: string, x: number, y: number, colour: Color3?, size: number?)
		local t = UI.text(parent, text, size or 34, {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(400, (size or 34) + 10),
			TextColor3 = colour or Color3.fromHex("8cff3a"), ZIndex = 90, Stroke = 3,
		})
		local sc = Instance.new("UIScale")
		sc.Scale = 0.3
		sc.Parent = t
		TweenService:Create(sc, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		TweenService:Create(t, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(x, y - 70) }):Play()
		task.delay(0.6, function()
			if not t.Parent then return end
			TweenService:Create(t, TweenInfo.new(0.5), { TextTransparency = 1 }):Play()
			local st = t:FindFirstChildOfClass("UIStroke")
			if st then TweenService:Create(st, TweenInfo.new(0.5), { Transparency = 1 }):Play() end
		end)
		task.delay(1.2, function() t:Destroy() end)
	end

	-- twinkling stars along the edges of a rectangle (never over its middle) while alive() returns true.
	-- A small pool of stars is recycled, and nothing is spawned while alive() is false.
	function UI.sparkles(parent: Instance, x: number, y: number, w: number, h: number, alive: () -> boolean)
		local pool: { TextLabel } = {}
		local function take(): TextLabel
			for _, s in pool do if not s.Visible then return s end end
			local s = Instance.new("TextLabel")
			s.BackgroundTransparency = 1
			s.Text = "\u{2726}"
			s.FontFace = UI.FONT
			s.AnchorPoint = Vector2.new(0.5, 0.5)
			s.Size = UDim2.fromOffset(28, 28)
			s.ZIndex = 70
			s.Visible = false
			local sc = Instance.new("UIScale")
			sc.Parent = s
			s.Parent = parent
			table.insert(pool, s)
			return s
		end
		task.spawn(function()
			while parent.Parent do
				if alive() then
					local s = take()
					local sc = s:FindFirstChildOfClass("UIScale") :: UIScale
					s.TextSize = math.random(14, 24)
					s.TextColor3 = Color3.fromHex(math.random() < 0.5 and "fff36b" or "ffffff")
					local px, py
					local side, out = math.random(1, 4), math.random() * 8
					if side == 1 then px, py = x + math.random() * w, y - out
					elseif side == 2 then px, py = x + math.random() * w, y + h + out
					elseif side == 3 then px, py = x - out, y + math.random() * h
					else px, py = x + w + out, y + math.random() * h end
					s.Position = UDim2.fromOffset(px, py)
					s.Rotation = 0
					sc.Scale = 0
					s.Visible = true
					local grow = TweenService:Create(sc, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
					grow.Completed:Once(function()
						local fade = TweenService:Create(sc, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0 })
						fade.Completed:Once(function() s.Visible = false end)
						fade:Play()
					end)
					TweenService:Create(s, TweenInfo.new(0.7), { Rotation = math.random(-90, 90) }):Play()
					grow:Play()
					task.wait(0.18 + math.random() * 0.2)
				else
					task.wait(0.5)
				end
			end
		end)
	end

	-- a gain popup (icon + "+1.4B") that bursts out near From, hangs a moment, then curves into Target while
	-- shrinking; Target pops when it lands. Scattered so several never overlap.
	-- opts: From (Vector2, root pixels), Target (GuiObject), Icon, Text, Gradient (ColorSequence), TextSize (46),
	--       Spread (Vector2 range, default 260 x 200), Sound ("BubblePop"), Max (7 on screen), OnLand()
	local liveCount: { [Instance]: number } = {}
	function UI.flyTo(root: GuiObject, opts)
		local max = opts.Max or 7
		if (liveCount[root] or 0) >= max then return end
		liveCount[root] = (liveCount[root] or 0) + 1
		local function done() liveCount[root] = math.max(0, (liveCount[root] or 1) - 1) end
		local base: Vector2 = opts.From
		local spread: Vector2 = opts.Spread or Vector2.new(260, 200)
		local o = base
		for _ = 1, 12 do
			o = base + Vector2.new(math.random(-spread.X, spread.X), math.random(-spread.Y, math.floor(spread.Y * 0.3)))
			local clear = true
			for _, other in root:GetChildren() do
				if other.Name == "FlyPop" then
					local p = (other :: Frame).Position
					if math.abs(p.X.Offset - o.X) < 210 and math.abs(p.Y.Offset - o.Y) < 64 then clear = false break end
				end
			end
			if clear then break end
		end
		local size = opts.TextSize or 46
		local pop = Instance.new("Frame")
		pop.Name = "FlyPop"
		pop.BackgroundTransparency = 1
		pop.AnchorPoint = Vector2.new(0.5, 0.5)
		pop.Size = UDim2.fromOffset(230, size + 18)
		pop.Position = UDim2.fromOffset(base.X, base.Y)
		pop.Rotation = math.random(-18, 18)
		pop.ZIndex = 40
		pop.Parent = root
		local sc = Instance.new("UIScale")
		sc.Scale = 0
		sc.Parent = pop
		if opts.Icon then
			UI.image(pop, opts.Icon, { Size = UDim2.fromOffset(size + 14, size + 14), AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 0, 0.5, 0), ZIndex = 41, Rotation = -12 })
		end
		local t = UI.text(pop, opts.Text or "", size, {
			AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, opts.Icon and size + 22 or 0, 0.5, 2),
			Size = UDim2.fromOffset(200, size + 10), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 42, Stroke = 4,
		})
		t.FontFace = UI.FONT_ITALIC
		local g = Instance.new("UIGradient")
		g.Rotation = 90
		g.Color = opts.Gradient or UI.seq({ "5ff0ff", "1f9fd6" })
		g.Parent = t
		if opts.Sound ~= false then UI.sound(opts.Sound or "BubblePop", 0.35) end
		-- 1) burst out to its spot with an overshoot, punch bigger, straighten
		TweenService:Create(pop, TweenInfo.new(0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Position = UDim2.fromOffset(o.X, o.Y), Rotation = 0 }):Play()
		local punch = TweenService:Create(sc, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.3 })
		punch.Completed:Once(function()
			TweenService:Create(sc, TweenInfo.new(0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		end)
		punch:Play()
		-- 2) hang with a little float
		task.delay(0.4, function()
			if pop.Parent then
				TweenService:Create(pop, TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
					{ Position = UDim2.fromOffset(o.X, o.Y - 10) }):Play()
			end
		end)
		-- 3) curve into the target, shrinking and tilting
		task.delay(0.8, function()
			if not pop.Parent then done() return end
			local target = o
			local tg: GuiObject? = opts.Target
			if tg then target = UI.toRoot(root, tg.AbsolutePosition + tg.AbsoluteSize / 2) end
			local from = Vector2.new(pop.Position.X.Offset, pop.Position.Y.Offset)
			local ctrl = Vector2.new(from.X + (target.X - from.X) * 0.2, math.min(from.Y, target.Y) - 140)
			local nv = Instance.new("NumberValue")
			nv.Changed:Connect(function(v)
				local p = from:Lerp(ctrl, v):Lerp(ctrl:Lerp(target, v), v)
				pop.Position = UDim2.fromOffset(p.X, p.Y)
				sc.Scale = 1 - 0.75 * v
				pop.Rotation = -14 * v
			end)
			local fly = TweenService:Create(nv, TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Value = 1 })
			fly.Completed:Once(function()
				nv:Destroy()
				pop:Destroy()
				done()
				if opts.OnLand then opts.OnLand() end
			end)
			fly:Play()
		end)
	end
end
