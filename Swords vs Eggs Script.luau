-- ===================================================================
-- Swords vs Eggs v2 | Stable & Balanced Steal Speed, Persistent Rarity
-- ===================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Stats = game:GetService("Stats")
local LP = Players.LocalPlayer
local PlayerGui = LP:WaitForChild("PlayerGui")

-- 1. Auto-Reload / Clean previous session safely to prevent double execution
if _G.SvE_Stable_Session and _G.SvE_Stable_Session.Cleanup then
    pcall(_G.SvE_Stable_Session.Cleanup)
end

local SESSION = {
    Alive = true,
    Connections = {},
}
_G.SvE_Stable_Session = SESSION

local function bind(conn)
    table.insert(SESSION.Connections, conn)
    return conn
end

SESSION.Cleanup = function()
    SESSION.Alive = false
    for _, c in ipairs(SESSION.Connections) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(SESSION.Connections)
    local oldUI = PlayerGui:FindFirstChild("SvE_Stable_UI")
    if oldUI then oldUI:Destroy() end
    local oldHUD = PlayerGui:FindFirstChild("SvE_Stable_HUD")
    if oldHUD then oldHUD:Destroy() end
end

-- Configuration & Full Rarity List
local CFG = {
    PetKeywords   = { "pet", "brainrot", "unit", "creature", "animal", "lelouche" },
    EggKeywords   = { "egg", "telur" },
    StealKeywords = { "steal", "curi", "claim", "take", "grab", "pick" },
    IgnoreKeywords= { "shop", "buy", "beli", "upgrade", "spin", "open", "gacha" },
    TreadKeywords = { "treadmill", "jog", "train", "exercise" },
    RarityOrder   = { 
        "common", "uncommon", "rare", "epic", "legendary", "mythic", 
        "cosmic", "secret", "demonic", "celestial", "ascendant", 
        "transcendent", "apex", "primordial", "empyrean" 
    },
    StealDelay    = 0.38, -- Dibuat stabil & tidak terlalu cepat agar tidak gagal
    FireCount     = 5,
    FailCooldown  = 1.5,
    ScanInterval  = 0.5,
}

local state = {
    steal = false,
    defend = false,
    treadmill = false,
    minWeight = 0,
    minIncome = 0,
    rarity = {}, -- Persistent Rarity Data Storage
    safe = nil,
}

local registry, blacklist = {}, {}
local lastCarry = 0
local activeTreadmillPart = nil
local cachedMapZone = "Main Zone"
local lastZoneCheck = 0

-------------------------------------------------------------------
-- Core Utilities & Suffix Parsing (K, M, B, T, Q, S)
-------------------------------------------------------------------
local function hrp()
    local c = LP.Character
    return c and c:FindFirstChild("HumanoidRootPart"), c
end

local function has(s, list)
    if not s then return false end
    s = string.lower(tostring(s))
    for _, k in ipairs(list) do
        if string.find(s, k, 1, true) then return true end
    end
    return false
end

local function hasIgnore(s)
    return has(s, CFG.IgnoreKeywords)
end

local SUF = { k = 1e3, m = 1e6, b = 1e9, t = 1e12, q = 1e15, s = 1e21 }
local function parseNum(s)
    if type(s) == "number" then return s end
    s = tostring(s):gsub(",", ""):lower()
    local n, suf = s:match("([%d%.]+)%s*([kmbqts]?)")
    n = tonumber(n)
    if not n then return 0 end
    return n * (SUF[suf] or 1)
end

local function formatShortNum(n)
    if not n or n <= 0 then return "0" end
    for _, s in ipairs({ {1e21, "s"}, {1e15, "q"}, {1e12, "t"}, {1e9, "b"}, {1e6, "m"}, {1e3, "k"} }) do
        if n >= s[1] then
            local val = n / s[1]
            return (val % 1 == 0 and string.format("%d%s", val, s[2]) or string.format("%.1f%s", val, s[2])):upper()
        end
    end
    return tostring(n)
end

local function posOf(inst)
    if not inst or not inst.Parent then return nil end
    if inst:IsA("BasePart") then return inst.Position end
    if inst:IsA("Model") then
        local ok, cf = pcall(function() return inst:GetPivot() end)
        if ok then return cf.Position end
    end
    local p = inst:FindFirstChildWhichIsA("BasePart", true)
    return p and p.Position
end

local function detectMapZone()
    local now = os.clock()
    if now - lastZoneCheck < 1.0 then return cachedMapZone end
    lastZoneCheck = now

    local r = hrp()
    if not r then return cachedMapZone end
    local closestZone, minD = cachedMapZone, math.huge
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("BasePart") then
            local low = string.lower(d.Name)
            if string.find(low, "zone", 1, true) or string.find(low, "map", 1, true) then
                local dist = (d.Position - r.Position).Magnitude
                if dist < minD then
                    minD = dist
                    closestZone = d.Name
                end
            end
        end
    end
    cachedMapZone = closestZone
    return cachedMapZone
end

local startPos
do
    local r = hrp()
    startPos = r and r.Position or Vector3.new(0, 10, 0)
end

-------------------------------------------------------------------
-- Pet Info & Ownership Detector
-------------------------------------------------------------------
local function getInfo(inst)
    local info = { texts = {} }
    local function consider(k, v)
        local lk = string.lower(tostring(k))
        if has(lk, { "rarity", "tier", "grade" }) then
            info.rarity = string.lower(tostring(v))
        elseif has(lk, { "weight", "mass", "kg" }) then
            info.weight = parseNum(v)
        elseif has(lk, { "income", "persec", "per_sec", "earn", "gps", "production", "money", "cash", "rate", "yield" }) then
            info.income = parseNum(v)
        elseif has(lk, { "owner", "userid", "player" }) then
            info.owner = v
        end
    end

    pcall(function()
        for k, v in pairs(inst:GetAttributes()) do consider(k, v) end
    end)

    pcall(function()
        for _, d in ipairs(inst:GetDescendants()) do
            if d:IsA("ValueBase") then
                local ok, v = pcall(function() return d.Value end)
                if ok then
                    if d:IsA("ObjectValue") then
                        if d.Value == LP or (LP.Character and d.Value == LP.Character) then info.owner = LP.Name end
                    else
                        consider(d.Name, v)
                    end
                end
            elseif d:IsA("TextLabel") or d:IsA("TextButton") then
                local t = d.Text
                if t and t ~= "" then
                    table.insert(info.texts, t)
                    local low = string.lower(t)
                    for _, r in ipairs(CFG.RarityOrder) do
                        if string.find(low, r, 1, true) then info.rarity = info.rarity or r end
                    end
                    local inc = t:match("([%d%.,]+%s*[KkMmBbTtQqSs]?)%s*/%s*[sS]") or t:match("([%d%.,]+%s*[KkMmBbTtQqSs]?)%s*[pP]er%s*[sS]ec")
                    if inc then info.income = info.income or parseNum(inc) end
                    local w = t:match("([%d%.,]+%s*[KkMmBbTtQqSs]?)%s*[kK][gG]") or t:match("([%d%.,]+)%s*[lL][bB]")
                    if w then info.weight = info.weight or parseNum(w) end
                    if string.find(low, string.lower(LP.Name), 1, true) or (LP.DisplayName and string.find(low, string.lower(LP.DisplayName), 1, true)) then
                        info.owner = LP.Name
                    end
                end
            end
        end
    end)

    if info.rarity then
        for _, r in ipairs(CFG.RarityOrder) do
            if string.find(info.rarity, r, 1, true) then info.rarity = r break end
        end
    end

    if not info.rarity then
        local lowName = string.lower(inst.Name)
        for _, r in ipairs(CFG.RarityOrder) do
            if string.find(lowName, r, 1, true) then info.rarity = r break end
        end
    end

    return info
end

local function isMine(inst, info)
    local o = info.owner
    if o ~= nil then
        o = tostring(o)
        if o == LP.Name or o == LP.DisplayName or o == tostring(LP.UserId) then return true end
    end
    local p = inst.Parent
    while p and p ~= workspace do
        if p.Name == LP.Name or (LP.DisplayName and p.Name == LP.DisplayName) or string.find(p.Name, tostring(LP.UserId), 1, true) then return true end
        local ow = p:GetAttribute("Owner") or p:GetAttribute("OwnerId") or p:GetAttribute("UserId")
        if ow and (tostring(ow) == LP.Name or tostring(ow) == tostring(LP.UserId)) then return true end
        p = p.Parent
    end
    return false
end

-------------------------------------------------------------------
-- Prompt, Click & Scanner
-------------------------------------------------------------------
local function findPrompt(inst)
    local fallback
    for _, p in ipairs(inst:GetDescendants()) do
        if p:IsA("ProximityPrompt") and p.Enabled then
            local txt = (p.ActionText or "") .. " " .. (p.ObjectText or "") .. " " .. p.Name
            if hasIgnore(txt) then continue end
            if has(txt, CFG.StealKeywords) then return p end
            fallback = fallback or p
        end
    end
    if fallback then
        local txt = (fallback.ActionText or "") .. " " .. (fallback.ObjectText or "")
        if hasIgnore(txt) then return nil end
    end
    return fallback
end

local function findClick(inst)
    return inst:FindFirstChildWhichIsA("ClickDetector", true)
end

local function inReg(inst)
    local p = inst.Parent
    while p and p ~= workspace do
        if registry[p] then return true end
        p = p.Parent
    end
    return false
end

local function classify(inst)
    if not (inst:IsA("Model") or (inst:IsA("BasePart") and not inst.Parent:IsA("Model"))) then return nil end
    if Players:GetPlayerFromCharacter(inst) then return nil end
    if LP.Character and inst:IsDescendantOf(LP.Character) then return nil end
    local n = inst.Name
    if hasIgnore(n) then return nil end
    local isEgg, isPet = has(n, CFG.EggKeywords), has(n, CFG.PetKeywords)
    if not (isEgg or isPet) and not inst:GetAttribute("Rarity") and not string.find(string.lower(inst:GetFullName()), "placedpets", 1, true) then return nil end
    if inReg(inst) then return nil end
    return (isEgg and not isPet and not findPrompt(inst)) and "Egg" or "Pet"
end

local isScanning = false
local function scan()
    if isScanning then return end
    isScanning = true
    for inst in pairs(registry) do
        if not inst.Parent or not inst.Parent.Parent then
            registry[inst] = nil
        end
    end
    local descendants = workspace:GetDescendants()
    for i, d in ipairs(descendants) do
        if not SESSION.Alive then break end
        if not registry[d] then
            local k = classify(d)
            if k then registry[d] = { kind = k } end
        end
        if i % 500 == 0 then
            RunService.Heartbeat:Wait()
        end
    end
    isScanning = false
end

local function passFilter(info)
    if state.minWeight > 0 and info.weight and info.weight < state.minWeight then return false end
    if state.minIncome > 0 and info.income and info.income < state.minIncome then return false end
    if state.minWeight > 0 and not info.weight then return false end
    if state.minIncome > 0 and not info.income then return false end
    if next(state.rarity) and info.rarity and not state.rarity[info.rarity] then return false end
    return true
end

local function candidates()
    local r = hrp()
    local out = {}
    if not r then return out end
    for inst, meta in pairs(registry) do
        if inst.Parent and meta.kind == "Pet" and (blacklist[inst] or 0) < os.clock() then
            local pr = findPrompt(inst)
            local cd = findClick(inst)
            if pr or cd then
                local info = getInfo(inst)
                if not isMine(inst, info) and passFilter(info) then
                    local p = posOf(inst)
                    if p then
                        table.insert(out, {
                            inst = inst, prompt = pr, click = cd, info = info, pos = p,
                            d = (p - r.Position).Magnitude
                        })
                    end
                end
            end
        end
    end
    table.sort(out, function(a, b)
        local ai, bi = a.info.income or 0, b.info.income or 0
        if ai ~= bi then return ai > bi end
        return a.d < b.d
    end)
    return out
end

local function autoSafe()
    if state.safe then return state.safe end
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("BasePart") and has(d.Name, { "safe", "base", "plot" }) then
            local mine = false
            local p = d
            while p and p ~= workspace do
                if p.Name == LP.Name or p:GetAttribute("Owner") == LP.Name or tostring(p:GetAttribute("OwnerId")) == tostring(LP.UserId) then
                    mine = true
                    break
                end
                p = p.Parent
            end
            if mine then return d.Position + Vector3.new(0, 4, 0) end
        end
    end
    local sp = LP.RespawnLocation or workspace:FindFirstChildWhichIsA("SpawnLocation", true)
    if sp then return sp.Position + Vector3.new(0, 4, 0) end
    return startPos
end

-------------------------------------------------------------------
-- UI Framework & Draggable Top-Center HUD
-------------------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "SvE_Stable_UI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 998
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = PlayerGui

-- Dedicated Draggable Top-Center HUD for FPS, Ping, Zone
local hudGui = Instance.new("ScreenGui")
hudGui.Name = "SvE_Stable_HUD"
hudGui.ResetOnSpawn = false
hudGui.IgnoreGuiInset = true
hudGui.DisplayOrder = 9999
hudGui.Parent = PlayerGui

local floatHUD = Instance.new("Frame", hudGui)
floatHUD.Size = UDim2.fromOffset(240, 52)
floatHUD.AnchorPoint = Vector2.new(0.5, 0)
floatHUD.Position = UDim2.new(0.5, 0, 0, 12)
floatHUD.BackgroundColor3 = Color3.fromRGB(15, 17, 26)
floatHUD.BackgroundTransparency = 0.15
floatHUD.Active = true

local function corner(o, r) local c = Instance.new("UICorner", o); c.CornerRadius = UDim.new(0, r or 10); return c end
local function stroke(o, col, thick, trans)
    local s = Instance.new("UIStroke", o)
    s.Color = col or Color3.fromRGB(45, 49, 70)
    s.Thickness = thick or 1
    s.Transparency = trans or 0.3
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    return s
end
corner(floatHUD, 12)
stroke(floatHUD, Color3.fromRGB(108, 92, 231), 1.5, 0.2)

-- Fitur Draggable untuk Floating HUD
do
    local dragging, ds, sp
    floatHUD.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, ds, sp = true, i.Position, floatHUD.Position
        end
    end)
    bind(UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - ds
            floatHUD.AnchorPoint = Vector2.new(0, 0)
            floatHUD.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
        end
    end))
    bind(UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end

local function label(parent, txt, size, color, bold, align)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Text = txt
    l.TextSize = size or 12
    l.TextColor3 = color or Color3.fromRGB(245, 246, 250)
    l.Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium
    l.TextXAlignment = align or Enum.TextXAlignment.Left
    l.Parent = parent
    return l
end

local hudFpsL = label(floatHUD, "FPS: --", 11, Color3.fromRGB(0, 184, 148), true)
hudFpsL.Position = UDim2.fromOffset(12, 6)
hudFpsL.Size = UDim2.new(0.5, 0, 0, 16)

local hudPingL = label(floatHUD, "Ping: --", 11, Color3.fromRGB(253, 203, 110), true)
hudPingL.Position = UDim2.fromOffset(125, 6)
hudPingL.Size = UDim2.new(0.5, 0, 0, 16)

local hudZoneL = label(floatHUD, "Zone: Scanning...", 11, Color3.fromRGB(162, 155, 254), true)
hudZoneL.Position = UDim2.fromOffset(12, 26)
hudZoneL.Size = UDim2.new(1, -16, 0, 16)
hudZoneL.TextTruncate = Enum.TextTruncate.AtEnd

local C = {
    bg        = Color3.fromRGB(16, 17, 24),
    surface   = Color3.fromRGB(23, 25, 36),
    surfaceHi = Color3.fromRGB(32, 35, 51),
    off       = Color3.fromRGB(48, 52, 74),
    acc       = Color3.fromRGB(108, 92, 231),
    accGlow   = Color3.fromRGB(162, 155, 254),
    text      = Color3.fromRGB(245, 246, 250),
    dim       = Color3.fromRGB(135, 142, 175),
    ok        = Color3.fromRGB(0, 184, 148),
    warn      = Color3.fromRGB(253, 203, 110),
    danger    = Color3.fromRGB(225, 112, 85),
    border    = Color3.fromRGB(45, 49, 70),
}

local function tween(obj, dur, props, style, dir)
    local t = TweenService:Create(obj, TweenInfo.new(dur, style or Enum.EasingStyle.Quart, dir or Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

local function pressEffect(btn)
    btn.MouseButton1Down:Connect(function()
        tween(btn, 0.08, { Size = btn.Size - UDim2.fromOffset(4, 4) })
    end)
    btn.MouseButton1Up:Connect(function()
        tween(btn, 0.12, { Size = btn.Size + UDim2.fromOffset(4, 4) })
    end)
end

local function showToast(msg, col)
    local toast = Instance.new("Frame", gui)
    toast.Size = UDim2.fromOffset(260, 38)
    toast.Position = UDim2.new(0.5, -130, 0, -50)
    toast.BackgroundColor3 = C.surfaceHi
    toast.BorderSizePixel = 0
    corner(toast, 8)
    stroke(toast, col or C.acc, 1.2, 0.3)

    local dot = Instance.new("Frame", toast)
    dot.Size = UDim2.fromOffset(8, 8)
    dot.Position = UDim2.fromOffset(12, 15)
    dot.BackgroundColor3 = col or C.acc
    corner(dot, 4)

    local tLbl = label(toast, msg, 11, C.text, true)
    tLbl.Position = UDim2.fromOffset(28, 0)
    tLbl.Size = UDim2.new(1, -34, 1, 0)

    tween(toast, 0.35, { Position = UDim2.new(0.5, -130, 0, 20) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    task.delay(2.2, function()
        if toast.Parent then
            tween(toast, 0.3, { Position = UDim2.new(0.5, -130, 0, -60), BackgroundTransparency = 1 }, Enum.EasingStyle.Quart)
            task.wait(0.3)
            toast:Destroy()
        end
    end)
end

-- Main Window
local W, H = 440, 520
local main = Instance.new("Frame", gui)
main.Name = "MainWindow"
main.Size = UDim2.fromOffset(W, H)
main.Position = UDim2.new(0.5, -W/2, 0.5, -H/2 - 30)
main.BackgroundColor3 = C.bg
main.BackgroundTransparency = 1
main.BorderSizePixel = 0
main.Active = true
main.ClipsDescendants = true
corner(main, 16)
local mainStroke = stroke(main, C.acc, 1.5, 1)

tween(main, 0.5, {
    Position = UDim2.new(0.5, -W/2, 0.5, -H/2),
    BackgroundTransparency = 0.02,
}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
tween(mainStroke, 0.5, { Transparency = 0.35 })

-- Header Bar
local top = Instance.new("Frame", main)
top.Size = UDim2.new(1, 0, 0, 48)
top.BackgroundColor3 = C.surface
top.BackgroundTransparency = 0.2
top.BorderSizePixel = 0

local title = label(top, "Swords vs Eggs v2", 15, C.text, true)
title.Position = UDim2.fromOffset(16, 6)
title.Size = UDim2.new(1, -120, 0, 18)

local subTitle = label(top, "Balanced Speed & Persistent Rarity", 10, C.accGlow, true)
subTitle.Position = UDim2.fromOffset(16, 24)
subTitle.Size = UDim2.new(1, -120, 0, 14)

local reloadBtn = Instance.new("TextButton", top)
reloadBtn.Size = UDim2.fromOffset(28, 28)
reloadBtn.Position = UDim2.new(1, -70, 0, 10)
reloadBtn.BackgroundColor3 = C.surfaceHi
reloadBtn.Text = "↻"
reloadBtn.TextColor3 = C.accGlow
reloadBtn.Font = Enum.Font.GothamBold
reloadBtn.TextSize = 14
reloadBtn.AutoButtonColor = false
corner(reloadBtn, 6)
stroke(reloadBtn, C.border, 1, 0.5)

reloadBtn.MouseButton1Click:Connect(function()
    table.clear(registry)
    table.clear(blacklist)
    lastZoneCheck = 0
    tween(reloadBtn, 0.4, { Rotation = reloadBtn.Rotation + 360 }, Enum.EasingStyle.Back)
    showToast("Registry & Cache Reset!", C.ok)
    task.spawn(scan)
end)

local minBtn = Instance.new("TextButton", top)
minBtn.Size = UDim2.fromOffset(28, 28)
minBtn.Position = UDim2.new(1, -36, 0, 10)
minBtn.BackgroundColor3 = C.surfaceHi
minBtn.Text = "–"
minBtn.TextColor3 = C.text
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 16
minBtn.AutoButtonColor = false
corner(minBtn, 6)
stroke(minBtn, C.border, 1, 0.5)

-- Draggable Main Window
do
    local dragging, ds, sp
    top.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, ds, sp = true, i.Position, main.Position
        end
    end)
    bind(UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - ds
            main.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
        end
    end))
    bind(UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end

local minimized = false
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    minBtn.Text = minimized and "+" or "–"
    if minimized then
        tween(main, 0.25, { Size = UDim2.fromOffset(W, 48) }, Enum.EasingStyle.Quart)
    else
        tween(main, 0.3, { Size = UDim2.fromOffset(W, H) }, Enum.EasingStyle.Back)
    end
end)

-- Tabs Navigation
local tabNav = Instance.new("Frame", main)
tabNav.Size = UDim2.new(1, 0, 0, 40)
tabNav.Position = UDim2.fromOffset(0, 48)
tabNav.BackgroundColor3 = C.surface
tabNav.BackgroundTransparency = 0.5
tabNav.BorderSizePixel = 0

local tabContainer = Instance.new("Frame", tabNav)
tabContainer.Size = UDim2.new(1, -20, 1, 0)
tabContainer.Position = UDim2.fromOffset(10, 0)
tabContainer.BackgroundTransparency = 1

local tabLayout = Instance.new("UIListLayout", tabContainer)
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
tabLayout.Padding = UDim.new(0, 10)

local pagesContainer = Instance.new("Frame", main)
pagesContainer.Size = UDim2.new(1, 0, 1, -88)
pagesContainer.Position = UDim2.fromOffset(0, 88)
pagesContainer.BackgroundTransparency = 1
pagesContainer.ClipsDescendants = true

local pages = {}
local tabButtons = {}

local function createTab(name)
    local btn = Instance.new("TextButton", tabContainer)
    btn.Size = UDim2.new(0, 120, 1, -8)
    btn.Position = UDim2.fromOffset(0, 4)
    btn.BackgroundColor3 = C.surfaceHi
    btn.Text = name
    btn.TextColor3 = C.dim
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.AutoButtonColor = false
    corner(btn, 8)
    stroke(btn, C.border, 1, 0.6)

    local page = Instance.new("ScrollingFrame", pagesContainer)
    page.Size = UDim2.new(1, 0, 1, 0)
    page.Position = UDim2.fromScale(1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = C.acc
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.CanvasSize = UDim2.new()
    page.Visible = false

    local pl = Instance.new("UIListLayout", page)
    pl.Padding = UDim.new(0, 10)
    pl.SortOrder = Enum.SortOrder.LayoutOrder
    local pp = Instance.new("UIPadding", page)
    pp.PaddingLeft = UDim.new(0, 14)
    pp.PaddingRight = UDim.new(0, 14)
    pp.PaddingTop = UDim.new(0, 12)
    pp.PaddingBottom = UDim.new(0, 14)

    table.insert(pages, page)
    table.insert(tabButtons, { btn = btn, page = page })
    return page
end

local page1 = createTab("Dashboard")
local page2 = createTab("Filters")
local page3 = createTab("Live Radar")

local activeTabIdx = 1
local function switchTab(idx)
    activeTabIdx = idx
    for i, data in ipairs(tabButtons) do
        local isActive = (i == idx)
        tween(data.btn, 0.22, {
            BackgroundColor3 = isActive and C.acc or C.surfaceHi,
            TextColor3 = isActive and C.text or C.dim
        })
        if isActive then
            data.page.Visible = true
            data.page.Position = UDim2.fromScale(1, 0)
            tween(data.page, 0.3, { Position = UDim2.fromScale(0, 0) }, Enum.EasingStyle.Quart)
        else
            tween(data.page, 0.2, { Position = UDim2.fromScale(-1, 0) }, Enum.EasingStyle.Quart)
            task.delay(0.22, function()
                if activeTabIdx ~= i then data.page.Visible = false end
            end)
        end
    end
end

for i, data in ipairs(tabButtons) do
    data.btn.MouseButton1Click:Connect(function()
        switchTab(i)
    end)
end
switchTab(1)

local function card(parent, height)
    local f = Instance.new("Frame", parent)
    f.Size = UDim2.new(1, 0, 0, height)
    f.BackgroundColor3 = C.surface
    corner(f, 12)
    stroke(f, C.border, 1, 0.5)
    return f
end

-- Dashboard Tab Content
local order1 = 0
local function nextOrd1() order1 += 1 return order1 end

local function toggle(parent, titleText, subtitleText, key)
    local row = Instance.new("TextButton", parent)
    row.Size = UDim2.new(1, 0, 0, 50)
    row.BackgroundColor3 = C.surface
    row.Text = ""
    row.AutoButtonColor = false
    row.LayoutOrder = nextOrd1()
    corner(row, 12)
    local rowStroke = stroke(row, C.border, 1, 0.5)

    local l = label(row, titleText, 13, C.text, true)
    l.Position = UDim2.fromOffset(14, 8)
    l.Size = UDim2.new(1, -75, 0, 18)

    local sub = label(row, subtitleText, 10, C.dim, false)
    sub.Position = UDim2.fromOffset(14, 26)
    sub.Size = UDim2.new(1, -75, 0, 14)

    local pill = Instance.new("Frame", row)
    pill.Size = UDim2.fromOffset(44, 22)
    pill.Position = UDim2.new(1, -56, 0.5, -11)
    pill.BackgroundColor3 = C.off
    corner(pill, 11)

    local knob = Instance.new("Frame", pill)
    knob.Size = UDim2.fromOffset(16, 16)
    knob.Position = UDim2.new(0, 3, 0.5, -8)
    knob.BackgroundColor3 = C.text
    corner(knob, 8)

    local function render()
        local on = state[key]
        tween(pill, 0.2, { BackgroundColor3 = on and C.acc or C.off })
        tween(knob, 0.22, {
            Position = on and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
        }, Enum.EasingStyle.Back)
        tween(rowStroke, 0.2, {
            Color = on and C.acc or C.border,
            Transparency = on and 0.2 or 0.5
        })
    end

    row.MouseButton1Click:Connect(function()
        state[key] = not state[key]
        if key == "treadmill" and not state[key] and activeTreadmillPart then
            local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum:Move(Vector3.zero, true) end
            activeTreadmillPart = nil
        end
        render()
        showToast(titleText .. ": " .. (state[key] and "ENABLED" or "DISABLED"), state[key] and C.ok or C.danger)
    end)
    render()
end

toggle(page1, "Auto Steal Pet", "Teleport & klaim pet stabil", "steal")
toggle(page1, "Auto Defend (Reactive)", "Serang orang sekitar saat target dicuri", "defend")
toggle(page1, "Auto Treadmill", "Latihan otomatis & keluar aman", "treadmill")

local acCard = card(page1, 52)
acCard.LayoutOrder = nextOrd1()
local acLayout = Instance.new("UIListLayout", acCard)
acLayout.FillDirection = Enum.FillDirection.Horizontal
acLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
acLayout.VerticalAlignment = Enum.VerticalAlignment.Center
acLayout.Padding = UDim.new(0, 10)

local function quickBtn(text, col, cb)
    local b = Instance.new("TextButton", acCard)
    b.Size = UDim2.new(0.46, 0, 0, 36)
    b.BackgroundColor3 = C.surfaceHi
    b.Text = text
    b.TextColor3 = C.text
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.AutoButtonColor = false
    corner(b, 8)
    stroke(b, col, 1, 0.4)
    pressEffect(b)
    b.MouseButton1Click:Connect(cb)
    return b
end

quickBtn("Set Safe Zone", C.ok, function()
    local r = hrp()
    if r then
        state.safe = r.Position + Vector3.new(0, 2, 0)
        showToast("Safe Zone Saved Successfully!", C.ok)
    end
end)

quickBtn("Dump Debug Info", C.acc, function()
    local r = hrp()
    local lines = { "== DEBUG DUMP SWORDS VS EGGS ==" }
    local items = {}
    for inst in pairs(registry) do
        local p = posOf(inst)
        if p and r then table.insert(items, { inst, (p - r.Position).Magnitude }) end
    end
    table.sort(items, function(a, b) return a[2] < b[2] end)
    for i = 1, math.min(#items, 10) do
        local inst = items[i][1]
        local info = getInfo(inst)
        table.insert(lines, string.format("%s | %s | %dm", inst:GetFullName(), inst.ClassName, items[i][2]))
        table.insert(lines, string.format("  rarity=%s weight=%s income=%s owner=%s mine=%s",
            tostring(info.rarity), tostring(info.weight), tostring(info.income), tostring(info.owner), tostring(isMine(inst, info))))
    end
    local s = table.concat(lines, "\n")
    print(s)
    if setclipboard then pcall(setclipboard, s) end
    showToast("Debug Dump Copied to Clipboard!", C.accGlow)
end)

-- Filters Tab Content
local order2 = 0
local function nextOrd2() order2 += 1 return order2 end

local fc = card(page2, 220)
fc.LayoutOrder = nextOrd2()
local ft = label(fc, "CUSTOM TARGET FILTERS (Gunakan 1s, 20b, 1t, dll)", 9, C.dim, true)
ft.Position = UDim2.fromOffset(14, 8)
ft.Size = UDim2.new(1, -28, 0, 14)

local function numInput(parent, text, y, key)
    local l = label(parent, text, 12, C.text, false)
    l.Position = UDim2.fromOffset(14, y)
    l.Size = UDim2.new(0.52, 0, 0, 28)

    local tb = Instance.new("TextBox", parent)
    tb.Size = UDim2.new(0.42, 0, 0, 28)
    tb.Position = UDim2.new(0.55, 0, 0, y)
    tb.BackgroundColor3 = C.bg
    tb.TextColor3 = C.text
    tb.Font = Enum.Font.GothamBold
    tb.TextSize = 12
    tb.Text = state[key] > 0 and formatShortNum(state[key]) or "0"
    tb.ClearTextOnFocus = false
    corner(tb, 8)
    local tbStroke = stroke(tb, C.border, 1, 0.5)

    tb.Focused:Connect(function()
        tween(tbStroke, 0.18, { Color = C.acc, Transparency = 0.1 })
        if tb.Text == "0" then tb.Text = "" end
    end)
    tb.FocusLost:Connect(function()
        tween(tbStroke, 0.18, { Color = C.border, Transparency = 0.5 })
        local n = parseNum(tb.Text)
        state[key] = n
        tb.Text = n > 0 and formatShortNum(n) or "0"
    end)
end

numInput(fc, "Minimum Weight (kg)", 32, "minWeight")
numInput(fc, "Minimum Income (/sec)", 68, "minIncome")

local chipHolder = Instance.new("ScrollingFrame", fc)
chipHolder.Position = UDim2.fromOffset(14, 106)
chipHolder.Size = UDim2.new(1, -28, 0, 104)
chipHolder.BackgroundTransparency = 1
chipHolder.CanvasSize = UDim2.new(0, 0, 0, 120)
chipHolder.ScrollBarThickness = 2

local grid = Instance.new("UIGridLayout", chipHolder)
grid.CellSize = UDim2.fromOffset(68, 18)
grid.CellPadding = UDim2.fromOffset(4, 4)

for _, r in ipairs(CFG.RarityOrder) do
    local b = Instance.new("TextButton", chipHolder)
    local isActive = state.rarity[r] ~= nil
    b.BackgroundColor3 = isActive and C.acc or C.off
    b.Text = r:sub(1, 1):upper() .. r:sub(2)
    b.TextColor3 = isActive and C.text or C.dim
    b.Font = Enum.Font.GothamBold
    b.TextSize = 9
    b.AutoButtonColor = false
    corner(b, 5)
    local chipStroke = stroke(b, isActive and C.accGlow or C.border, 1, isActive and 0.2 or 0.7)

    b.MouseButton1Click:Connect(function()
        local active = not state.rarity[r]
        state.rarity[r] = active or nil
        tween(b, 0.18, {
            BackgroundColor3 = active and C.acc or C.off,
            TextColor3 = active and C.text or C.dim
        })
        tween(chipStroke, 0.18, {
            Color = active and C.accGlow or C.border,
            Transparency = active and 0.2 or 0.7
        })
    end)
end

-- Live Radar Tab Content
local order3 = 0
local function nextOrd3() order3 += 1 return order3 end

local radarHeader = label(page3, "LIVE RADAR & SCANNER", 10, C.dim, true)
radarHeader.LayoutOrder = nextOrd3()

local radarBox = card(page3, 290)
radarBox.LayoutOrder = nextOrd3()

local list = Instance.new("ScrollingFrame", radarBox)
list.Size = UDim2.new(1, -12, 1, -12)
list.Position = UDim2.fromOffset(6, 6)
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.ScrollBarThickness = 3
list.ScrollBarImageColor3 = C.acc
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.CanvasSize = UDim2.new()

local ll = Instance.new("UIListLayout", list)
ll.Padding = UDim.new(0, 4)
ll.SortOrder = Enum.SortOrder.LayoutOrder

local rowPool = {}
local function getRow(idx)
    if rowPool[idx] then
        rowPool[idx].Visible = true
        return rowPool[idx]
    end
    local row = Instance.new("Frame", list)
    row.Size = UDim2.new(1, 0, 0, 24)
    row.BackgroundColor3 = C.bg
    row.BackgroundTransparency = 0.5
    row.LayoutOrder = idx
    corner(row, 6)

    local badge = Instance.new("Frame", row)
    badge.Name = "Badge"
    badge.Size = UDim2.fromOffset(3, 16)
    badge.Position = UDim2.fromOffset(4, 4)
    badge.BackgroundColor3 = C.dim
    corner(badge, 2)

    local lbl = label(row, "", 11, C.text, false)
    lbl.Name = "Txt"
    lbl.Position = UDim2.fromOffset(14, 0)
    lbl.Size = UDim2.new(1, -18, 1, 0)
    lbl.TextTruncate = Enum.TextTruncate.AtEnd

    rowPool[idx] = row
    return row
end

local function fmt(n)
    if not n then return "?" end
    for _, s in ipairs({ { 1e21, "s" }, { 1e15, "q" }, { 1e12, "t" }, { 1e9, "b" }, { 1e6, "m" }, { 1e3, "k" } }) do
        if n >= s[1] then return string.format("%.1f%s", n / s[1], s[2]):upper() end
    end
    return tostring(math.floor(n * 10) / 10)
end

local function refreshList()
    local rp = hrp()
    local items = {}
    for inst, meta in pairs(registry) do
        local p = posOf(inst)
        if p then
            local info = meta.kind == "Pet" and getInfo(inst) or {}
            table.insert(items, {
                inst = inst,
                meta = meta,
                info = info,
                d = rp and (rp.Position - p).Magnitude or 0,
                stealable = meta.kind == "Pet" and findPrompt(inst) ~= nil and not isMine(inst, info)
            })
        end
    end
    table.sort(items, function(a, b) return a.d < b.d end)

    local shown = math.min(#items, 35)
    local currentMap = detectMapZone()
    for i = 1, shown do
        local it = items[i]
        local row = getRow(i)
        local badge = row:FindFirstChild("Badge")
        local txtLbl = row:FindFirstChild("Txt")

        if it.meta.kind == "Egg" then
            badge.BackgroundColor3 = C.warn
            txtLbl.TextColor3 = C.dim
            txtLbl.Text = string.format("[EGG] %s • %s • %dm", it.inst.Name, currentMap, math.floor(it.d))
        else
            badge.BackgroundColor3 = it.stealable and C.ok or C.acc
            txtLbl.TextColor3 = it.stealable and C.ok or C.text
            txtLbl.Text = string.format("[PET] %s • %s/s • %skg • %s • %dm%s",
                it.inst.Name, fmt(it.info.income), fmt(it.info.weight),
                it.info.rarity or "common", math.floor(it.d), it.stealable and " ✓" or "")
        end
    end
    for i = shown + 1, #rowPool do
        rowPool[i].Visible = false
    end
end

-------------------------------------------------------------------
-- Background Loops & Execution
-------------------------------------------------------------------
local frames, acc = 0, 0
bind(RunService.RenderStepped:Connect(function(dt)
    frames += 1
    acc += dt
    if acc >= 0.5 then
        local fps = math.floor(frames / acc)
        frames, acc = 0, 0

        local ping = 0
        pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)

        hudFpsL.Text = string.format("FPS: %d", fps)
        hudPingL.Text = string.format("Ping: %dms", ping)
        hudZoneL.Text = "Zone: " .. detectMapZone()
    end
end))

local function tp(v3)
    local r = hrp()
    if r then r.CFrame = CFrame.new(v3) end
end

local function tool()
    local _, c = hrp()
    if not c then return end
    local t = c:FindFirstChildWhichIsA("Tool")
    if t then return t end
    local bpk = LP:FindFirstChildOfClass("Backpack")
    t = bpk and bpk:FindFirstChildOfClass("Tool")
    local h = c:FindFirstChildOfClass("Humanoid")
    if t and h then h:EquipTool(t) end
    return c:FindFirstChildOfClass("Tool")
end

-- Stable & Balanced Steal Logic
local function steal(c)
    local r = hrp()
    if not r then return end
    local safe = autoSafe()
    
    r.CFrame = CFrame.new(c.pos + Vector3.new(0, 2.5, 0), c.pos)
    RunService.Heartbeat:Wait()
    
    if state.defend then
        local activeTool = tool()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character then
                local hr = p.Character:FindFirstChild("HumanoidRootPart")
                local hum = p.Character:FindFirstChildOfClass("Humanoid")
                if hr and hum and hum.Health > 0 then
                    local dist = (hr.Position - c.pos).Magnitude
                    if dist <= 30 then
                        for _ = 1, 3 do
                            if activeTool then pcall(function() activeTool:Activate() end) end
                            RunService.Heartbeat:Wait()
                        end
                    end
                end
            end
        end
    end
    
    if c.prompt then
        pcall(function()
            c.prompt.HoldDuration = 0
            c.prompt.RequiresLineOfSight = false
            c.prompt.MaxActivationDistance = 1e4
        end)
    end
    
    for _ = 1, CFG.FireCount do
        if c.prompt and fireproximityprompt then pcall(fireproximityprompt, c.prompt) end
        if c.click and fireclickdetector then pcall(fireclickdetector, c.click) end
        RunService.Heartbeat:Wait()
    end
    
    tp(safe)
    lastCarry = os.clock()
    blacklist[c.inst] = os.clock() + CFG.FailCooldown
    showToast("Stolen: " .. c.inst.Name, C.ok)
end

-- Stable Auto Steal Loop
task.spawn(function()
    while SESSION.Alive and task.wait(CFG.StealDelay) do
        if state.steal and hrp() then
            local listC = candidates()
            if listC[1] then
                pcall(steal, listC[1])
            end
        end
    end
end)

-- Auto Treadmill Loop
task.spawn(function()
    while SESSION.Alive and task.wait(0.4) do
        if state.treadmill and hrp() then
            local r = hrp()
            local best, bd
            for _, d in ipairs(workspace:GetDescendants()) do
                if (d:IsA("Model") or d:IsA("BasePart")) and has(d.Name, CFG.TreadKeywords) then
                    local p = posOf(d)
                    if p then
                        local dist = (p - r.Position).Magnitude
                        if not bd or dist < bd then best, bd = d, dist end
                    end
                end
            end
            if best then
                activeTreadmillPart = best
                local p = posOf(best)
                if (r.Position - p).Magnitude > 8 then
                    r.CFrame = CFrame.new(p + Vector3.new(0, 3, 0), p)
                end
                for _, d in ipairs(best:GetDescendants()) do
                    if d:IsA("ProximityPrompt") and fireproximityprompt then pcall(fireproximityprompt, d) end
                end
                local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
                if hum then
                    hum:MoveTo(p)
                end
            end
        end
    end
end)

-- Scanner & Radar Loop
task.spawn(function()
    pcall(scan)
    pcall(refreshList)
    while SESSION.Alive and task.wait(CFG.ScanInterval) do
        pcall(scan)
        pcall(refreshList)
    end
end)

bind(workspace.DescendantAdded:Connect(function(d)
    task.defer(function()
        if not SESSION.Alive then return end
        local k = classify(d)
        if k then registry[d] = { kind = k } end
    end)
end))

print("[Swords vs Eggs v2] Stable Speed & Persistent Filter Loaded Successfully!")