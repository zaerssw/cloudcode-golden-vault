-- UIFocus (client): hide every ScreenGui except the ones a "mode" keeps, and put them back exactly as they were.
--   UIFocus.Push("carry", { MainHUD = true })     -- while carrying a baddie: only the HUD (it shows just RUN!!)
--   UIFocus.Push("cutscene", { TutorialWarning = true })
--   UIFocus.Pop("carry")
-- Modes stack: the most recently pushed active mode decides what shows (a cutscene during a carry shows only the
-- cutscene; when it pops, the carry's HUD comes back). Guis that open or close themselves while hidden are
-- remembered and come back in that state. Also hides the Roblox player list, backpack, emotes and health bar
-- (chat stays), restoring whatever they were.
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")

local UIFocus = {}
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local modes: { [string]: { [string]: boolean } } = {}
local order: { string } = {} -- push order, newest last
local orig: { [ScreenGui]: boolean } = {}
local conns: { [ScreenGui]: RBXScriptConnection } = {}
local addedConn: RBXScriptConnection? = nil
-- what WE last set each gui to. Property-changed signals fire later (deferred), so a flag around our own writes
-- can't tell our changes from the game's; comparing against what we set can.
local expected: { [ScreenGui]: boolean } = {}
local CORE = { Enum.CoreGuiType.PlayerList, Enum.CoreGuiType.Backpack, Enum.CoreGuiType.EmotesMenu, Enum.CoreGuiType.Health }
local coreWas: { [Enum.CoreGuiType]: boolean }? = nil

local function active(): boolean return next(modes) ~= nil end
local function allowed(gui: ScreenGui): boolean
	local top = order[#order]
	local keep = top and modes[top]
	return keep == nil or keep[gui.Name] == true
end
local function enforce(gui: ScreenGui)
	local want = orig[gui] == true and allowed(gui)
	expected[gui] = want
	if gui.Enabled ~= want then gui.Enabled = want end
end
local function track(gui: Instance)
	if not gui:IsA("ScreenGui") then return end
	if orig[gui] == nil then
		orig[gui] = gui.Enabled
		conns[gui] = gui:GetPropertyChangedSignal("Enabled"):Connect(function()
			if gui.Enabled == expected[gui] then return end -- our own write arriving late
			orig[gui] = gui.Enabled -- it opened / closed itself: remember that for later
			enforce(gui)
		end)
	end
	enforce(gui)
end
local function setCore(hide: boolean)
	if hide and not coreWas then
		coreWas = {}
		for _, t in CORE do
			local ok, v = pcall(function() return StarterGui:GetCoreGuiEnabled(t) end)
			coreWas[t] = not ok or v
			pcall(function() StarterGui:SetCoreGuiEnabled(t, false) end)
		end
	elseif not hide and coreWas then
		for t, v in coreWas do pcall(function() StarterGui:SetCoreGuiEnabled(t, v) end) end
		coreWas = nil
	end
end

local function apply()
	if active() then
		setCore(true)
		for _, gui in playerGui:GetChildren() do track(gui) end
		for gui in orig do if gui.Parent then enforce(gui) end end
		if not addedConn then addedConn = playerGui.ChildAdded:Connect(function(g) if active() then track(g) end end) end
	else
		for _, c in conns do c:Disconnect() end -- stop listening first, then put everything back
		table.clear(conns)
		for gui, was in orig do if gui.Parent then gui.Enabled = was end end
		table.clear(orig)
		table.clear(expected)
		if addedConn then addedConn:Disconnect(); addedConn = nil end
		setCore(false)
	end
end

function UIFocus.Push(name: string, keep: { [string]: boolean })
	local i = table.find(order, name)
	if i then table.remove(order, i) end
	table.insert(order, name)
	modes[name] = keep
	apply()
end
function UIFocus.Pop(name: string)
	if modes[name] == nil then return end
	modes[name] = nil
	local i = table.find(order, name)
	if i then table.remove(order, i) end
	apply()
end
-- a gui opening / closing ITSELF while a mode is active: use this instead of gui.Enabled = ... so it is remembered
-- right away. (Setting Enabled directly is only seen when the deferred Changed signal arrives; if a Pop runs first, the
-- old state is restored later and the gui pops back up - e.g. the tutorial's WARNING! after the carry ended.)
function UIFocus.SetEnabled(gui: ScreenGui, on: boolean)
	if orig[gui] ~= nil then
		orig[gui] = on
		enforce(gui)
	else
		gui.Enabled = on
	end
end

function UIFocus.IsActive(name: string?): boolean
	if name then return modes[name] ~= nil end
	return active()
end

return UIFocus
