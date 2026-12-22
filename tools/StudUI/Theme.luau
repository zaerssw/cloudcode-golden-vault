-- StudUI.Theme: the look every piece shares. Change these to re-skin a whole game.
return function(UI)
	-- Fredoka One: rounded heavy sticker font (stat numbers use it slanted)
	UI.FONT = Font.new("rbxasset://fonts/families/FredokaOne.json")
	UI.FONT_ITALIC = Font.new("rbxasset://fonts/families/FredokaOne.json", Enum.FontWeight.Regular, Enum.FontStyle.Italic)
	UI.OUTLINE = Color3.fromRGB(26, 20, 46) -- default text / slab outline
	UI.DARK = Color3.fromHex("1b1b1b")    -- outline used on windows, cards and buttons
	UI.STUDS = "rbxassetid://99680301410340" -- 4x4 grid of studs per tile
	UI.REF_HEIGHT = 1013                    -- layouts are written for a screen this many pixels tall

	-- shared art (uploaded images)
	UI.ASSETS = {
		Lock = "rbxassetid://105501482024573",     -- padlock (Lock 2nd Outline)
		Sunburst = "rbxassetid://84262206339086",  -- many-ray sunburst (ui-resources.com, by Quelly)
		Moon = "rbxassetid://95062811131414",      -- white crescent moon
		Robux = utf8.char(0xE002),                  -- Robux glyph (use in text)
	}

	-- the built-in icon pack (StudUI.Icons): 390 uploaded outlined icons, name -> id
	UI.ICONS = require(script.Parent:WaitForChild("Icons"))

	-- UI.icon("Green Cash") -> its "1st Outline" id; UI.icon("Green Cash", 2) -> "2nd Outline".
	-- Exact keys work too (UI.icon("Fire Outline")). Returns "" (and warns) for an unknown name.
	function UI.icon(name: string, style: number?): string
		local I = UI.ICONS
		local tries = style == 2 and { name .. " 2nd Outline", name .. " 1st Outline" }
			or { name .. " 1st Outline", name .. " 2nd Outline" }
		table.insert(tries, 1, name)
		table.insert(tries, name .. " Outline")
		for _, k in tries do
			if I[k] then return I[k] end
		end
		warn("StudUI.icon: no icon named " .. name)
		return ""
	end

	-- the icons the screens use, by role. They default to the pack, so nothing needs uploading;
	-- override any of them per game (UI.ICON.cash = UI.icon("Golden Cash") or your own "rbxassetid://...").
	UI.ICON = {
		height = UI.icon("Full Body"),
		speed = UI.icon("Blue Shoe"),
		cash = UI.icon("Green Cash"),
		coins = UI.icon("Golden Coin"),
		gems = UI.icon("Blue Diamond"),
		robux = UI.icon("Green Robux"),
		friends = UI.icon("Friend"),
		offline = UI.icon("Golden Clock"),
		trails = UI.icon("Blue Trail"),
		plot = UI.icon("Red House"),
		index = UI.icon("Blue Book"),
		gift = UI.icon("Purple Gift"),
		freeGift = UI.icon("Red Gift"),
		pets = UI.icon("Paw"),
		eggs = UI.icon("Egg"),
		backpack = UI.icon("Backpack"),
		wheel = UI.icon("Wheel"),
		shop = UI.icon("Golden Shopping Cart"),
		rebirth = UI.icon("Rebirth"),
		settings = UI.icon("Settings 1"),
		codes = UI.icon("Codes"),
		trade = UI.icon("Trade"),
		stats = UI.icon("Stats"),
		quests = UI.icon("Scroll"),
		luck = UI.icon("Clover"),
		boost = UI.icon("Rocket"),
		vip = UI.icon("VIP"),
		star = UI.icon("Golden Star"),
		trophy = UI.icon("Golden Trophy"),
		lock = UI.icon("Lock"),
		music = UI.icon("Music ON"),
		musicOff = UI.icon("Music OFF"),
		sound = UI.icon("Sound ON"),
		soundOff = UI.icon("Sound OFF"),
	}

	UI.GREEN_TEXT = Color3.fromHex("3cff36") -- "CLAIMED", "CLAIM!"
end
