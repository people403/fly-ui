-- CX_AntiHit v1.2.0 — Catch A Pet And Ride It
-- Fluent UI + verified CFrame-freeze engine. Guardian bodies stay visible (Transparency=0).
-- Every BasePart in Workspace.Guardians and Camera.BossSleepBodies is cached with its home
-- CFrame and overwritten on RenderStepped, so the boss is still drawn but stops moving.

local CONFIG = {
	ENABLED = true,
	FREEZE_GUARDIAN_PARTS = true,
	FREEZE_SLEEP_BODY_PARTS = true,
	RESTORE_VISIBILITY = true,
	CACHE_REFRESH_INTERVAL = 3,
	ENSURE_HUMANOID_STATES = true,

	UI_SOURCE = "https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua",
	UI_TITLE = "CX ANTI HIT",
	UI_SUBTITLE = "catch a pet and ride it",
	UI_TAB_WIDTH = 160,
	UI_SIZE_X = 520,
	UI_SIZE_Y = 430,
	UI_THEME = "Darker",
	UI_ACRYLIC = false,
	UI_MINIMIZE_KEY = Enum.KeyCode.LeftControl,
	UI_NOTIFY_DURATION = 5,
	UI_TOGGLE_KEY = "CX_AntiHitEnabled",
	UI_KEYBIND_KEY = "CX_AntiHitHotkey",
	UI_KEYBIND_DEFAULT = "LeftAlt",
}

local Players = cloneref(game:GetService("Players"))
local RunService = cloneref(game:GetService("RunService"))
local Workspace = cloneref(game:GetService("Workspace"))

local LocalPlayer = Players.LocalPlayer
local getgenv = getgenv
local task = task
local os = os
local typeof = typeof
local pcall = pcall
local pairs = pairs
local ipairs = ipairs
local table = table
local Enum = Enum
local loadstring = loadstring
local type = type
local tostring = tostring
local format = string.format

local OLD_ENGINE = getgenv().CX_AntiHit
local OLD_UI = getgenv().CX_AntiHit_UI

local function countMap(t)
	local n = 0
	for _ in pairs(t) do n = n + 1 end
	return n
end

local function isAlive(inst)
	return typeof(inst) == "Instance" and inst.Parent ~= nil
end

local function cleanupEngine(target)
	if not target then return end
	for _, conn in ipairs(target.connections or {}) do
		pcall(function() conn:Disconnect() end)
	end
	target.connections = {}
	table.clear(target.parts or {})
end

local function cleanupUI(target)
	if not target then return end
	for _, conn in ipairs(target.connections or {}) do
		pcall(function() conn:Disconnect() end)
	end
	target.connections = {}
	pcall(function()
		if target.fluent then target.fluent:Destroy() end
	end)
	target.fluent = nil
	target.window = nil
end

cleanupUI(OLD_UI)
cleanupEngine(OLD_ENGINE)

local STATE = {
	enabled = CONFIG.ENABLED,
	connections = {},
	parts = {},
	lastRefresh = 0,
	epoch = (OLD_ENGINE and OLD_ENGINE.epoch or 0) + 1,
}

local UI = {
	epoch = (OLD_UI and OLD_UI.epoch or 0) + 1,
	connections = {},
	fluent = nil,
	window = nil,
}

getgenv().CX_AntiHit = STATE
getgenv().CX_AntiHit_UI = UI

local function notify(title, content, sub)
	if not UI.fluent then return end
	pcall(function()
		UI.fluent:Notify({
			Title = title,
			Content = content,
			SubContent = sub,
			Duration = CONFIG.UI_NOTIFY_DURATION,
		})
	end)
end

local function ensureHumanoidStates()
	if not CONFIG.ENSURE_HUMANOID_STATES then return end
	local char = LocalPlayer.Character
	if not char then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	local states = {
		Enum.HumanoidStateType.FallingDown,
		Enum.HumanoidStateType.Ragdoll,
		Enum.HumanoidStateType.GettingUp,
		Enum.HumanoidStateType.Dead,
		Enum.HumanoidStateType.Physics,
	}
	for _, st in ipairs(states) do
		pcall(function() hum:SetStateEnabled(st, true) end)
	end
end

local function cachePartsFrom(root)
	if not root then return end
	for _, o in ipairs(root:GetDescendants()) do
		if o:IsA("BasePart") and not STATE.parts[o] then
			local ok, cf = pcall(function() return o.CFrame end)
			if ok then STATE.parts[o] = cf end
			if CONFIG.RESTORE_VISIBILITY then
				pcall(function() o.Transparency = 0 end)
			end
		end
	end
end

local function refreshCache()
	for part in pairs(STATE.parts) do
		if not isAlive(part) then STATE.parts[part] = nil end
	end

	if CONFIG.FREEZE_GUARDIAN_PARTS then
		local folder = Workspace:FindFirstChild("Guardians")
		if folder then
			for _, model in ipairs(folder:GetChildren()) do
				if model:IsA("Model") then cachePartsFrom(model) end
			end
		end
	end

	if CONFIG.FREEZE_SLEEP_BODY_PARTS then
		local cam = Workspace:FindFirstChild("Camera")
		local bodies = cam and cam:FindFirstChild("BossSleepBodies")
		if bodies then
			for _, model in ipairs(bodies:GetChildren()) do
				if model:IsA("Model") then cachePartsFrom(model) end
			end
		end
	end
end

local function applyFreeze()
	for part, home in pairs(STATE.parts) do
		if isAlive(part) then
			pcall(function() part.CFrame = home end)
		end
	end
end

local function setEnabled(value)
	STATE.enabled = value and true or false
	if STATE.enabled then
		ensureHumanoidStates()
		refreshCache()
	else
		table.clear(STATE.parts)
	end
	print("[CX_AntiHit] " .. (STATE.enabled and "ON" or "OFF") .. " parts=" .. tostring(countMap(STATE.parts)))
	return STATE.enabled
end

local function toggle()
	return setEnabled(not STATE.enabled)
end

local function statusText()
	return format(
		"enabled: %s | epoch: %d | cached parts: %d | engine connections: %d | freeze: RenderStepped | visibility: forced 0",
		tostring(STATE.enabled), STATE.epoch, countMap(STATE.parts), #STATE.connections
	)
end

local function unloadAll()
	cleanupEngine(STATE)
	cleanupUI(UI)
	getgenv().CX_AntiHit = nil
	getgenv().CX_AntiHit_UI = nil
	print("[CX_AntiHit] unloaded epoch=" .. tostring(STATE.epoch))
end

ensureHumanoidStates()
refreshCache()

local renderConn = RunService.RenderStepped:Connect(function()
	if not STATE.enabled then return end
	local now = os.clock()
	if now - STATE.lastRefresh >= CONFIG.CACHE_REFRESH_INTERVAL then
		STATE.lastRefresh = now
		refreshCache()
	end
	applyFreeze()
end)
STATE.connections[#STATE.connections + 1] = renderConn

local charConn = LocalPlayer.CharacterAdded:Connect(function()
	task.wait(0.5)
	ensureHumanoidStates()
	refreshCache()
end)
STATE.connections[#STATE.connections + 1] = charConn

local uiSync = false
local okLib, Fluent = pcall(function()
	return loadstring(game:HttpGet(CONFIG.UI_SOURCE))()
end)

if okLib and type(Fluent) == "table" then
	UI.fluent = Fluent
	local okWindow, Window = pcall(function()
		return Fluent:CreateWindow({
			Title = CONFIG.UI_TITLE,
			SubTitle = CONFIG.UI_SUBTITLE,
			TabWidth = CONFIG.UI_TAB_WIDTH,
			Size = UDim2.fromOffset(CONFIG.UI_SIZE_X, CONFIG.UI_SIZE_Y),
			Acrylic = CONFIG.UI_ACRYLIC,
			Theme = CONFIG.UI_THEME,
			MinimizeKey = CONFIG.UI_MINIMIZE_KEY,
		})
	end)

	if okWindow and Window then
		UI.window = Window

		local Tabs = {
			Main = Window:AddTab({ Title = "Anti Hit", Icon = "" }),
		}
		Window:SelectTab(1)

		local Section = Tabs.Main:AddSection("control")

		local enableToggle = Section:AddToggle(CONFIG.UI_TOGGLE_KEY, {
			Title = "Anti Hit",
			Description = "freeze guardian + sleep body, boss tetap terlihat",
			Default = STATE.enabled,
			Callback = function(value)
				if uiSync then return end
				uiSync = true
				pcall(function() setEnabled(value) end)
				uiSync = false
			end,
		})

		Section:AddKeybind(CONFIG.UI_KEYBIND_KEY, {
			Title = "hotkey",
			Description = "toggle anti hit cepat",
			Mode = "Toggle",
			Default = CONFIG.UI_KEYBIND_DEFAULT,
			Callback = function(value)
				if uiSync then return end
				uiSync = true
				pcall(function() setEnabled(value) end)
				pcall(function() enableToggle:SetValue(value) end)
				uiSync = false
			end,
		})

		Section:AddButton({
			Title = "refresh cache",
			Description = "scan ulang guardian + sleep body",
			Callback = function()
				refreshCache()
				notify("refresh", format("cached parts: %d", countMap(STATE.parts)), "guardian + sleep body")
			end,
		})

		Section:AddButton({
			Title = "status",
			Description = "lihat status engine live",
			Callback = function()
				pcall(function()
					Window:Dialog({
						Title = "status",
						Content = statusText(),
						Buttons = {
							{ Title = "ok", Callback = function() end },
						},
					})
				end)
			end,
		})

		Section:AddButton({
			Title = "unload",
			Description = "matikan freeze dan tutup UI",
			Callback = function()
				unloadAll()
			end,
		})

		Section:AddParagraph({
			Title = "mechanism",
			Content = "cframe semua BasePart ditimpa tiap RenderStepped. transparency dipaksa 0 supaya bos tetap kelihatan.",
		})

		notify("CX Anti Hit", "loaded", "boss terlihat, guardian diam")
	else
		print("[CX_AntiHit] UI window failed: " .. tostring(Window))
	end
else
	print("[CX_AntiHit] UI load failed: " .. tostring(Fluent))
end

STATE.setEnabled = setEnabled
STATE.toggle = toggle
STATE.unload = unloadAll

getgenv().CX_AntiHit_On = function() setEnabled(true) end
getgenv().CX_AntiHit_Off = function() setEnabled(false) end
getgenv().CX_AntiHit_Toggle = function() toggle() end
getgenv().CX_AntiHit_Refresh = function() refreshCache() end
getgenv().CX_AntiHit_Unload = function() unloadAll() end
getgenv().CX_AntiHit_Status = function()
	local s = statusText()
	print(s)
	return s
end

print("[CX_AntiHit] loaded epoch=" .. tostring(STATE.epoch) .. " parts=" .. tostring(countMap(STATE.parts)) .. " uiEpoch=" .. tostring(UI.epoch))