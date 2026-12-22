-- StudUI.Badge: small red badge ("NEW!", "!", "3") that pulses gently.
local TweenService = game:GetService("TweenService")

return function(UI)
	-- props: any TextLabel properties (Position, AnchorPoint, TextSize, Size ...)
	function UI.badge(parent: Instance, text: string, props: { [string]: any }?): TextLabel
		local f = Instance.new("TextLabel")
		f.Name = "Badge"
		f.FontFace = UI.FONT
		f.Text = text
		f.TextSize = 24
		f.TextColor3 = Color3.new(1, 1, 1)
		f.BackgroundColor3 = Color3.fromRGB(225, 25, 35)
		f.AutomaticSize = Enum.AutomaticSize.X
		f.Size = UDim2.fromOffset(32, 32)
		f.ZIndex = 60
		for k, v in props or {} do (f :: any)[k] = v end
		UI.corner(f, 3)
		UI.stroke(f, 3, UI.OUTLINE, true)
		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, 6)
		pad.PaddingRight = UDim.new(0, 6)
		pad.Parent = f
		f.Parent = parent
		local pulse = Instance.new("UIScale")
		pulse.Parent = f
		TweenService:Create(pulse, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, math.random() * 0.5), { Scale = 1.1 }):Play()
		return f
	end
end
