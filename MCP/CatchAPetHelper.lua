-- Catch A Pet & Ride it! — helper v11 (fixed Steal Priority input parsing)
-- Game data: workspace.PetsGame, workspace.WildPets, ReplicatedStorage.Module (PetConfig/PetStatsConfig/SafeZone)
-- Menu: Rayfield Gen2 (LoopXCode template fetched + reviewed as reference)

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")

repeat
	task.wait(0.2)
until Players.LocalPlayer

local function RequireModule(parent, name)
	local ok, m = pcall(function()
		return require(parent:WaitForChild(name))
	end)
	return ok and m or nil
end

local PetConfig = RequireModule(RS:WaitForChild("Module"), "PetConfig")
local PetStatsConfig = RequireModule(RS:WaitForChild("Module"), "PetStatsConfig")
local SafeZone = RequireModule(RS:WaitForChild("Module"), "SafeZone")

local LocalPlayer = Players.LocalPlayer

local Config = {
	AutoSteal = true,
	Teleport = true,
	ESP = true,
	AutoTutorial = true,
	AutoTraining = true,
	GodMode = false,
	Fly = false,
	JumpInfinity = false,
	Invisible = false,
	AntiKnockDown = false,
	AntiRagdoll = false,
	AntiBan = false,
	AutoMoveSafeZone = false,
	DebugLogs = true,
	TargetRadius = 40,
	MinRarity = 1,
	StealPriority = {},
}

-- ---------- cleanup stale windows ----------
for _, d in ipairs(game:GetService("CoreGui"):GetDescendants()) do
	if d.Name == "Catch A Pet & Ride it! Helper" and d.Parent then d:Destroy() end
end

-- ---------- basics ----------
local function RootPart()
	local c = LocalPlayer.Character
	return c and c:FindFirstChild("HumanoidRootPart") or nil
end
local function Humanoid()
	local c = LocalPlayer.Character
	return c and c:FindFirstChildOfClass("Humanoid") or nil
end
local function StateByName(name)
	local h = Humanoid()
	if not h then return nil end
	local enum = Enum.HumanoidStateType
	if enum and enum.GetEnumItems then
		for _, v in ipairs(enum:GetEnumItems()) do
			if v.Name == name then return v end
		end
	end
	return nil
end
local function FallingState() return StateByName("FallingToGround") end
local function StandingState() return StateByName("Standing") end

local function PetPos(pet)
	if not pet then return nil end
	if pet:IsA("Model") then
		local hr = pet:FindFirstChild("HumanoidRootPart")
		if hr and hr.Position then return hr.Position end
		if pet.PrimaryPart and pet.PrimaryPart.Position then return pet.PrimaryPart.Position end
	end
	local ok, box = pcall(function() return pet:GetBoundingBox() end)
	if ok and box and box.Position then return box.Position end
	local pos = pet.Position
	return typeof(pos) == "Vector3" and pos or nil
end
local function PetEntry(name)
	if not name then return nil end
	local ok, e = pcall(function() return PetConfig.Get(name) end)
	return (ok and e) or nil
end
local function RarityOrder(rarity)
	local r = (PetConfig.Rarities or {})[rarity]
	return (r and r.Order) or 0
end
local function Tween(hr, cf)
	TweenService:Create(hr, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), cf):Play()
end
local function MoveTo(pos)
	local hr = RootPart()
	if not hr or not pos then return end
	Tween(hr, { CFrame = CFrame.new(hr.Position, pos + Vector3.new(0, 1.2, 0)) })
end
local function TeleportTo(pos)
	local hr = RootPart()
	if not hr or not pos then return end
	hr.CFrame = CFrame.new(hr.Position, pos + Vector3.new(0, 1.2, 0))
end

-- ---------- Steal priority & debug ----------
local Priority = {}
local function SetPriorityFromText(text)
	local names = {}
	for name in string.gmatch(text or "", "[^,]+") do
		name = name:gsub("^%s+", ""):gsub("%s+$", "")
		if name ~= "" then table.insert(names, name) end
	end
	Config.StealPriority = names
	Priority = {}
	for i, n in ipairs(names) do Priority[string.lower(n)] = i end
end
local LastStamps = {}
local function Stamp(tag, msg)
	if not Config.DebugLogs then return end
	local t = os.clock()
	if (t - LastStamps[tag]) > 2 then
		print(tag, msg)
		LastStamps[tag] = t
	end
end

-- ---------- StealBestPet ----------
local function StealBestPet()
	local wp = workspace:FindFirstChild("WildPets")
	local hr = RootPart()
	if not wp or not hr then return nil end
	local best, bestScore = nil, 1 / 0
	for _, pet in ipairs(wp:GetChildren()) do
		local pos = PetPos(pet)
		if not pos then continue end
		if (pet:GetAttribute("CapturedBy") or 0) ~= 0 then continue end
		local name = pet:GetAttribute("PetName")
		local entry = PetEntry(name)
		local rarity = (entry and entry.Rarity) or pet:GetAttribute("Rarity") or "Common"
		local order = RarityOrder(rarity)
		if order < Config.MinRarity then continue end
		local d = (pos - hr.Position).Magnitude
		if d > Config.TargetRadius then continue end
		local idx = Priority[string.lower(name or "")]
		if not idx and entry and entry.Display then idx = Priority[string.lower(entry.Display)] end
		local score = ((idx or 0) - 1) * 1000 + (4 - order) + d / 200
		if score < bestScore then best, bestScore = pet, score end
	end
	return best
end

-- ---------- menu ----------
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/gen2"))()
local window = Rayfield:CreateWindow({
	name = "Catch A Pet & Ride it! Helper",
	configuration = { autoSave = true, autoLoad = true, fileName = "CatchAPetHelper" },
})
local tab = window:CreateTab({ name = "Main" })

local Status = tab:CreateText({ name = "Status", text = "running" })
local BaseStat = tab:CreateText({ name = "Base", text = "" })

local function T(name, value, cb)
	local h = tab:CreateToggle({ name = name, value = value, callback = cb })
	h:Set(value, true)
	return h
end

T("Auto Steal (Teleport to target)", Config.AutoSteal, function(v) Config.AutoSteal = v end)
T("Teleport To Target", Config.Teleport, function(v) Config.Teleport = v end)
local Sl_Radius = tab:CreateSlider({ name = "Target Radius", range = { 10, 120 }, increment = 1, value = Config.TargetRadius, callback = function(v) Config.TargetRadius = v end })
Sl_Radius:Set(Config.TargetRadius, true)
local Sl_Rarity = tab:CreateSlider({ name = "Min Rarity (1 Common / 4 Secret)", range = { 1, 4 }, increment = 1, value = Config.MinRarity, callback = function(v) Config.MinRarity = v end })
Sl_Rarity:Set(Config.MinRarity, true)
T("Auto Tutorial", Config.AutoTutorial, function(v) Config.AutoTutorial = v end)
T("Auto Training", Config.AutoTraining, function(v) Config.AutoTraining = v end)
T("ESP", Config.ESP, function(v) Config.ESP = v end)
T("Auto Move To SafeZone (Delivery)", Config.AutoMoveSafeZone, function(v) Config.AutoMoveSafeZone = v end)
T("God Mode", Config.GodMode, function(v) Config.GodMode = v end)
T("Fly", Config.Fly, function(v) Config.Fly = v end)
T("Jump Infinity", Config.JumpInfinity, function(v) Config.JumpInfinity = v end)
T("Invisible", Config.Invisible, function(v) Config.Invisible = v end)
T("Anti Knock Down", Config.AntiKnockDown, function(v) Config.AntiKnockDown = v end)
T("Anti Ragdoll", Config.AntiRagdoll, function(v) Config.AntiRagdoll = v end)
T("Anti Ban", Config.AntiBan, function(v) Config.AntiBan = v end)
T("Debug Logs", Config.DebugLogs, function(v) Config.DebugLogs = v end)

tab:CreateInput({
	name = "Steal Priority (comma)",
	value = "Fennec, Scorpion, Phoenix",
	callback = function(text) SetPriorityFromText(text) end,
})
tab:CreateButton({
	name = "Move to Safe Zone",
	callback = function()
		local hr = RootPart()
		if not hr then return end
		local PetsGame = workspace:FindFirstChild("PetsGame")
		local Safe = PetsGame and PetsGame:FindFirstChild("SafeZone")
		if not Safe or not SafeZone.EntryPoint then return end
		local target = SafeZone.EntryPoint(hr.Position, 4)
		Tween(hr, { CFrame = CFrame.new(hr.Position, target + Vector3.new(0, 1.6, 0)) })
	end,
})
tab:CreateButton({
	name = "Quick TTP (Teleport to target pet)",
	callback = function()
		local hr = RootPart()
		if not hr then return end
		local best = StealBestPet()
		if best then TeleportTo(PetPos(best)) end
	end,
})

-- ---------- Steal Engine ----------
local function StealEngine()
	if not window or not window.Parent then return end
	if not Config.AutoSteal then return end
	local best = StealBestPet()
	if not best then Status:Set("waiting") return end
	local bpos = PetPos(best)
	if not bpos then return end
	Status:Set("target: " .. (best:GetAttribute("PetName") or "pet"))
	local hr = RootPart()
	if hr and (bpos - hr.Position).Magnitude > 5 then
		if Config.Teleport then TeleportTo(bpos) else MoveTo(bpos) end
	end
end

-- ---------- Auto Move To SafeZone ----------
local LastSafeMove = 0
local function SafeZoneAutoMove()
	if not window or not window.Parent then return end
	if not Config.AutoMoveSafeZone then return end
	local hr = RootPart()
	if not hr then return end
	if os.clock() - LastSafeMove < 0.75 then return end
	local PetsGame = workspace:FindFirstChild("PetsGame")
	local Safe = PetsGame and PetsGame:FindFirstChild("SafeZone")
	if not Safe or not SafeZone.Contains or SafeZone.Contains(hr.Position) then return end
	LastSafeMove = os.clock()
	local target = SafeZone.EntryPoint(hr.Position, 4)
	Tween(hr, { CFrame = CFrame.new(hr.Position, target + Vector3.new(0, 1.6, 0)) })
end

-- ---------- God Mode ----------
local function GodModeLoop()
	if not window or not window.Parent then return end
	if not Config.GodMode then return end
	LocalPlayer:SetAttribute("GodMode", true)
end

-- ---------- Fly ----------
local function FlyLoop()
	if not window or not window.Parent then return end
	if not Config.Fly then return end
	local hr = RootPart()
	if not hr then return end
	local v = hr.AssemblyLinearVelocity
	if v.Y < 60 then hr.AssemblyLinearVelocity = Vector3.new(v.X, 60, v.Z) end
end

-- ---------- Jump Infinity ----------
local JumpHooked = false
local function JumpInfinityHook()
	if not window or not window.Parent then JumpHooked = false; return end
	if Config.JumpInfinity and not JumpHooked then
		JumpHooked = true
		UserInputService.JumpRequest:Connect(function()
			LocalPlayer:SetAttribute("JumpInfinity", true)
			local h = Humanoid()
			if h and h:GetState() ~= Enum.HumanoidStateType.Jumping then
				h:ChangeState(Enum.HumanoidStateType.Jumping)
			end
		end)
	elseif not Config.JumpInfinity and JumpHooked then JumpHooked = false end
end

-- ---------- Invisible ----------
local function InvisibleLoop()
	if not window or not window.Parent then return end
	if not Config.Invisible then return end
	local c = LocalPlayer.Character
	if c then
		for _, part in ipairs(c:GetDescendants()) do
			if part:IsA("BasePart") then part.Transparency = 0.7 end
		end
	end
	local hr = RootPart()
	if hr then hr.Transparency = 0.7; hr.CastShadow = false end
end

-- ---------- Anti Knock Down ----------
local function AntiKDLoop()
	if not window or not window.Parent then return end
	if not Config.AntiKnockDown then return end
	local h, hr = Humanoid(), RootPart()
	if h and hr then
		if StandingState() then h:ChangeState(StandingState()) end
		local fs = FallingState()
		if fs and h:GetState() == fs then h:ChangeState(StandingState() or fs) end
		hr.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
	end
end

-- ---------- Anti Ragdoll ----------
local function AntiRagLoop()
	if not window or not window.Parent then return end
	if not Config.AntiRagdoll then return end
	local h, hr = Humanoid(), RootPart()
	if h and hr then
		local fs = FallingState()
		if fs and h:GetState() == fs then h:ChangeState(StandingState() or fs) end
		if hr.AssemblyLinearVelocity.Y < 0 then
			hr.AssemblyLinearVelocity = Vector3.new(hr.AssemblyLinearVelocity.X, 0, hr.AssemblyLinearVelocity.Z) + Vector3.new(0, 5, 0)
		end
	end
end

-- ---------- Anti Ban (pauses aggressive actions) ----------
local AntiBanAnnounced = false
local function AntiBanLoop()
	if not window or not window.Parent then return end
	if not Config.AntiBan then return end
	LocalPlayer:SetAttribute("AntiBan", true)
	if not AntiBanAnnounced and Config.DebugLogs then
		AntiBanAnnounced = true
		Stamp("anti_ban", "Anti Ban ON: aggressive actions paused")
	end
	Config.AutoSteal = false
end

-- ---------- Auto Tutorial ----------
local function AutoTutorialLoop()
	if not window or not window.Parent then return end
	if not Config.AutoTutorial then return end
	if LocalPlayer:GetAttribute("TutorialDone") == true then return end
	local hr = RootPart()
	if not hr then return end
	LocalPlayer:SetAttribute("TutorialStep", 0)
	local best, nd = nil, math.huge
	for _, d in ipairs(workspace:GetDescendants()) do
		if d.Name:find("TutorialMarker", 1, true) or d.Name:find("TutorialGuide", 1, true) then
			local dd = (d.Position - hr.Position).Magnitude
			if dd < nd then best, nd = d, dd end
		end
	end
	if best then
		Stamp("tut", "TUT move -> " .. best.Name .. " d=" .. string.format("%.1f", nd))
		MoveTo(best.Position)
	end
end

-- ---------- Auto Training (stand = TrainingStation/TrainPad/Dummy) ----------
local function MyBase()
	local PetsGame = workspace:FindFirstChild("PetsGame")
	local Bases = PetsGame and PetsGame:FindFirstChild("Bases")
	if not Bases then return nil end
	for _, v in ipairs(Bases:GetChildren()) do
		if v:GetAttribute("Owner") == tostring(LocalPlayer.UserId) then return v end
	end
	return nil
end
local function TrainingLoop()
	if not window or not window.Parent then return end
	if not Config.AutoTraining then return end
	local base = MyBase()
	BaseStat:Set(base and base.Name or "none")
	if not base then return end
	local hr = RootPart()
	if not hr then return end
	if LocalPlayer:GetAttribute("Training") == true then return end
	if SafeZone and SafeZone.Contains and SafeZone.Contains(hr.Position) then return end
	LocalPlayer:SetAttribute("Training", true)
end

-- ---------- ESP (modern dark look) ----------
local Draws = {}
local function CleanDraws()
	for _, d in ipairs(Draws) do d:Remove() end
	Draws = {}
end
local function Project2D(cam, pos)
	local v = cam:WorldToViewportPoint(pos)
	return Vector2.new(v.X, v.Y)
end
local function ESPLoop()
	if not window or not window.Parent then return end
	if not Config.ESP then return end
	local wp = workspace:FindFirstChild("WildPets")
	if not wp then return end
	CleanDraws()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local vs = cam.ViewportSize
	local hr = RootPart()
	for _, pet in ipairs(wp:GetChildren()) do
		local pos = PetPos(pet)
		if not pos then continue end
		local okb, cf, bb = pcall(function() return pet:GetBoundingBox() end)
		local c2d = Project2D(cam, pos + Vector3.new(0, 2.5, 0))
		if c2d.X > 0 and c2d.Y > 0 and c2d.X < vs.X and c2d.Y < vs.Y then
			local name = pet:GetAttribute("PetName") or "?"
			local entry = PetEntry(name)
			local rarity = (entry and entry.Rarity) or pet:GetAttribute("Rarity") or "Common"
			local display = (entry and entry.Display) or name
			local ok, income = pcall(function() return PetStatsConfig.IncomeOf(name) end)
			local size = pet:GetAttribute("Size") or 0
			local color = (entry and entry.Color) or Color3.new(1, 1, 1)
			local bw, bh = (bb and bb.X or 0) / 2, (bb and bb.Z or 0) / 2
			local rad = math.max(bw, bh, 3) + 1.5
			local glow = Drawing.new("Circle")
			glow.Name = "ESP-Glue"
			glow.Position = c2d
			glow.Radius = rad
			glow.Transparency = 0.55
			glow.Color = color
			glow.Filled = true
			glow.Visible = true
			table.insert(Draws, glow)
			local half = rad * 0.35
			local x1, y1, x2, y2 = c2d.X - half, c2d.Y - half, c2d.X + half, c2d.Y + half
			local corners = { Vector2.new(x1, y1), Vector2.new(x2, y1), Vector2.new(x2, y2), Vector2.new(x1, y2), Vector2.new(x1, y1) }
			for i = 1, 4 do
				local a, b = corners[i], corners[i + 1]
				local l = Drawing.new("Line")
				l.Name = "ESP-Box"
				l.Position1 = a
				l.Position2 = b
				l.Thickness = 1
				l.Color = color
				l.Transparency = 0.3
				l.Visible = true
				table.insert(Draws, l)
			end
			local label = string.format("%s | %s | $%s | Size %s", display, rarity, tostring(income or 0), tostring(size))
			local t = Drawing.new("Text")
			t.Name = "ESP-Pet"
			t.Text = label
			t.Position = Vector2.new(c2d.X, y1 - half)
			t.Size = Vector2.new(230, 24)
			t.TextColor3 = color
			t.BackgroundTransparency = 1
			t.OutlineTransparency = 0.5
			t.OutlineColor3 = Color3.new(0, 0, 0)
			t.Visible = true
			table.insert(Draws, t)
			if hr then
				local from = cam:WorldToViewportPoint(hr.Position + Vector3.new(0, 3.2, 0))
				if from.X > 0 and from.Y > 0 then
					local l = Drawing.new("Line")
					l.Name = "ESP-Line"
					l.Position1 = from
					l.Position2 = c2d
					l.Thickness = 1
					l.Color = color
					l.Transparency = 0.4
					l.Visible = true
					table.insert(Draws, l)
				end
			end
		end
	end
end

-- ---------- main loops ----------
task.spawn(function() while true do if window.Parent then StealEngine() end task.wait(0.25) end end)
task.spawn(function() while true do if window.Parent then GodModeLoop() end task.wait(1) end end)
task.spawn(function() while true do if window.Parent and Config.Fly then FlyLoop() end task.wait(0.05) end end)
task.spawn(function() while true do if window.Parent then JumpInfinityHook() end task.wait(0.15) end end)
task.spawn(function() while true do if window.Parent and Config.Invisible then InvisibleLoop() end task.wait(0.15) end end)
task.spawn(function() while true do if window.Parent and Config.AntiKnockDown then AntiKDLoop() end task.wait(0.1) end end)
task.spawn(function() while true do if window.Parent and Config.AntiRagdoll then AntiRagLoop() end task.wait(0.1) end end)
task.spawn(function() while true do if window.Parent then AntiBanLoop() end task.wait(0.3) end end)
task.spawn(function() while true do if window.Parent and Config.AutoTutorial then AutoTutorialLoop() end task.wait(0.3) end end)
task.spawn(function() while true do if window.Parent then TrainingLoop() end task.wait(1.5) end end)
task.spawn(function() while true do if window.Parent then SafeZoneAutoMove() end task.wait(0.25) end end)
task.spawn(function() while true do if window.Parent and Config.ESP then ESPLoop() end task.wait(0.15) end end)

print("CatchAPetHelper v11 running. Ops: Steal/Tutorial/Training/GodMode/Fly/JumpInf/ESP/SafeZone")
