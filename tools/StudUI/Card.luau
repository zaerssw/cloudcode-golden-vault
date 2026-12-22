-- StudUI.Card: reward cards. Flat glossy face, thick outline, whole studs (none cut off at the edges),
-- and a dim layer for claimed / locked cards.
return function(UI)
	-- opts: Name, X, Y, W, H (to the outside of the outline), Outline (4), Colour (hex) or
	--       Gradient (ColorSequence) + GradientRotation.
	-- Children with ZIndex < 4 are darkened by UI.cardDim; give labels that should stay bright ZIndex 5.
	-- returns face, face (the second value is kept for older code)
	function UI.card(parent: Instance, opts): (Frame, Frame)
		local o = opts.Outline or 4
		local face = UI.solid(parent, opts.Name or "Card", UDim2.fromOffset(opts.X + o, opts.Y + o),
			UDim2.fromOffset(opts.W - 2 * o, opts.H - 2 * o), Color3.new(1, 1, 1), 2)
		face.ClipsDescendants = true
		UI.corner(face, 2)
		UI.stroke(face, o, Color3.fromHex("060403"), true)
		if opts.Gradient then
			UI.gradientFill(face, opts.Gradient, opts.GradientRotation or 90)
		else
			local c = Color3.fromHex(opts.Colour)
			UI.gradientFill(face, ColorSequence.new({
				ColorSequenceKeypoint.new(0, c:Lerp(Color3.new(1, 1, 1), 0.12)),
				ColorSequenceKeypoint.new(0.5, c),
				ColorSequenceKeypoint.new(1, c:Lerp(Color3.new(1, 1, 1), 0.12)),
			}), 90)
		end
		UI.fitStuds(face, { Cell = 36, Alpha = 0.55, ZIndex = 1 })
		local dim = UI.solid(face, "Dim", UDim2.new(), UDim2.fromScale(1, 1), Color3.new(0, 0, 0), 4)
		dim.BackgroundTransparency = 0.2 -- locked / claimed cards are ~80% darker
		dim.Visible = false
		return face, face
	end

	function UI.cardDim(face: Frame, on: boolean)
		(face:FindFirstChild("Dim") :: Frame).Visible = on
	end
end
