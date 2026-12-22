-- StudUI.Sound: UI sounds from the library's own Sounds folder (Hover, Click, BubblePop).
-- Point it at another folder with UI.setSoundFolder(folder).
local SoundService = game:GetService("SoundService")

return function(UI)
	local folder: Instance? = script.Parent:FindFirstChild("Sounds")
	local lastHover = 0

	function UI.setSoundFolder(f: Instance)
		folder = f
	end

	-- play a sound by name. pitchJitter (e.g. 0.3) plays a copy at a random pitch, so repeats don't sound identical.
	function UI.sound(name: string, pitchJitter: number?)
		local s = folder and folder:FindFirstChild(name)
		if not (s and s:IsA("Sound")) then return end
		if name == "Hover" then
			-- don't machine-gun the hover sound when the mouse sweeps across a row of buttons
			local now = os.clock()
			if now - lastHover < 0.06 then return end
			lastHover = now
		end
		if pitchJitter then
			local c = s:Clone()
			c.PlaybackSpeed = s.PlaybackSpeed * (1 - pitchJitter / 3 + math.random() * pitchJitter)
			c.Parent = SoundService
			c:Play()
			c.Ended:Once(function() c:Destroy() end)
			task.delay(4, function() if c.Parent then c:Destroy() end end)
		else
			SoundService:PlayLocalSound(s)
		end
	end
end
