--[[
	StudUI — a drop-in library for chunky Roblox simulator UI (studded slabs, sticker text, reward
	windows, juicy effects). Copy this whole ModuleScript (with its children) into ReplicatedStorage of any
	game, then from a LocalScript:

		local UI = require(game.ReplicatedStorage.StudUI)
		local screen = Instance.new("ScreenGui", player.PlayerGui)
		local root = UI.root(screen)          -- lay out in pixels for a 1013px-tall screen; scales to fit

		UI.button(root, { X = 40, Y = 40, W = 220, H = 76, Text = "Play", OnClick = function() end })
		local win = UI.window(screen, root, { W = 630, H = 488, Title = "Shop", Bar = UI.BAR.purple })
		win.Open()

	Modules (each one adds its functions to the same UI table):
		Util        seq, shade, evalSeq, gradientFill          colour-sequence helpers
		Theme       FONT, OUTLINE, STUDS, ASSETS, ICONS, icon, ICON  look, shared assets, built-in icon pack (Icons)
		Core        root, text, label, image, solid, stroke, corner, gradient, centre, toRoot
		Sound       sound, setSoundFolder                       hover / click / bubble pop (Sounds folder)
		Motion      press, iconMove, float (shared loop, skips hidden UI), breathe, popIn, shine (synced)
		Slab        slab                                        studded 3D slab (HUD buttons / tiles)
		Window      window, header, closeTile, blur, BAR        reward-style windows with studded title bars
		Card        card, cardDim                               reward cards (whole studs, dim when locked)
		Effects     popText, sparkles, flyTo                    floating text, sparkles, fly-to-stat (no confetti)
		Badge       badge                                       NEW! / ! / count badges
		Components  button, progressBar, toggle, tile, pillButton, statRow,
		            countTo (count-up numbers), tooltip, confirm (Yes / No dialog)

	Every size is in reference pixels (screen 1013 tall). See each module for its options.
]]
local UI = {}
for _, name in { "Util", "Theme", "Core", "Sound", "Motion", "Slab", "Window", "Card", "Effects", "Badge", "Components" } do
	require(script:WaitForChild(name))(UI)
end
return UI
