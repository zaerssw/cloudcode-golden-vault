-- StudUI.Util: colour-sequence helpers used across the library.
return function(UI)
	-- { "ff0000", "00ff00", ... } -> evenly spaced ColorSequence
	function UI.seq(list: { string }): ColorSequence
		local kps = {}
		for i, hex in list do
			table.insert(kps, ColorSequenceKeypoint.new((i - 1) / math.max(1, #list - 1), Color3.fromHex(hex)))
		end
		if #kps == 1 then table.insert(kps, ColorSequenceKeypoint.new(1, kps[1].Value)) end
		return ColorSequence.new(kps)
	end

	-- every keypoint blended toward `to` by t (lighter / darker copies of a gradient)
	function UI.shade(cs: ColorSequence, to: Color3, t: number): ColorSequence
		local kps = {}
		for _, k in cs.Keypoints do table.insert(kps, ColorSequenceKeypoint.new(k.Time, k.Value:Lerp(to, t))) end
		return ColorSequence.new(kps)
	end

	-- colour of a ColorSequence at time t (0..1)
	function UI.evalSeq(cs: ColorSequence, t: number): Color3
		local kp = cs.Keypoints
		if t <= kp[1].Time then return kp[1].Value end
		for k = 2, #kp do
			if t <= kp[k].Time then
				local a, b = kp[k - 1], kp[k]
				return a.Value:Lerp(b.Value, (t - a.Time) / math.max(1e-6, b.Time - a.Time))
			end
		end
		return kp[#kp].Value
	end

	-- fill a frame with a gradient (sets a white background, because UIGradient multiplies with it)
	function UI.gradientFill(f: GuiObject, cs: ColorSequence, rot: number?): UIGradient
		f.BackgroundColor3 = Color3.new(1, 1, 1)
		local g = Instance.new("UIGradient")
		g.Color = cs
		g.Rotation = rot or 90
		g.Parent = f
		return g
	end
end
