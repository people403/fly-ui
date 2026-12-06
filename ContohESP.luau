--// Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

--// Chilli Hub Inspired ESP Config
local ESPConfig = {
    Enabled = true,
    ToggleKey = Enum.KeyCode.Q,
    MaxDistance = 1500,
    FixedSize = true,      -- true = ukuran teks konsisten di layar, false = mengikuti jarak
    ShowInfo = true,       -- Tampilkan jarak [m] & HP

    -- Player ESP
    ESPPlayers = true,
    TeamCheck = false,
    PlayerSize = 14,
    PlayerColor = Color3.fromRGB(255, 92, 40),

    -- Pet / Guard ESP
    ESPGuards = true,
    ESPPets = true,
    GuardSize = 13,
    PetSize = 13,
    GuardColor = Color3.fromRGB(251, 191, 36),
    PetColor = Color3.fromRGB(56, 189, 248),

    -- Folder pencarian tambahan jika nama folder di game berbeda
    TargetFolders = { "Guards", "Pets", "NPCs", "Enemies", "Mobs" }
}

--// Root Container
local GuiParent = (gethui and gethui()) or CoreGui
local Existing = GuiParent:FindFirstChild("ChilliStyleESP_UI")
if Existing then
    Existing:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ChilliStyleESP_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = GuiParent

local BillboardHolder = Instance.new("Folder")
BillboardHolder.Name = "ESP_Holder"
BillboardHolder.Parent = ScreenGui

local ESPCache = {}     -- [Model] = { Gui = BillboardGui, Label = TextLabel, Category = "Player" | "Guard" | "Pet" }
local TrackedEntities = {} -- [Model] = "Guard" | "Pet"

--// Helper: Cari anchor part terbaik pada model
local function GetAnchorPart(model)
    if not model or not model.Parent then return nil end
    if model:IsA("BasePart") then return model end
    return model:FindFirstChild("Head")
        or model:FindFirstChild("HumanoidRootPart")
        or model.PrimaryPart
        or model:FindFirstChildWhichIsA("BasePart", true)
end

--// Helper: Klasifikasi Guard atau Pet
local function ClassifyEntity(model)
    if not model or not model:IsA("Model") then return nil end
    if Players:GetPlayerFromCharacter(model) then return nil end

    local lowerName = string.lower(model.Name)
    local parentName = model.Parent and string.lower(model.Parent.Name) or ""
    local hum = model:FindFirstChildOfClass("Humanoid")

    if string.find(lowerName, "guard") or string.find(parentName, "guard") or string.find(lowerName, "enemy") or string.find(parentName, "enemy") then
        return "Guard"
    end

    if string.find(lowerName, "pet") or string.find(parentName, "pet") then
        return "Pet"
    end

    if hum and hum.Health > 0 then
        return "Guard"
    end

    return nil
end

--// Scan Entity secara berkala agar tidak membebani tiap frame
task.spawn(function()
    while ScreenGui.Parent do
        local found = {}

        for _, folderName in ipairs(ESPConfig.TargetFolders) do
            local folder = workspace:FindFirstChild(folderName)
            if folder then
                for _, desc in ipairs(folder:GetDescendants()) do
                    local cat = ClassifyEntity(desc)
                    if cat then
                        found[desc] = cat
                    end
                end
            end
        end

        for _, child in ipairs(workspace:GetChildren()) do
            local cat = ClassifyEntity(child)
            if cat then
                found[child] = cat
            end
        end

        TrackedEntities = found
        task.wait(1.5)
    end
end)

--// Buat atau perbarui BillboardGui
local function EnsureBillboard(model, category)
    local anchor = GetAnchorPart(model)
    if not anchor then return nil end

    local entry = ESPCache[model]
    if not entry then
        local bb = Instance.new("BillboardGui")
        bb.Name = "ESP_" .. model.Name
        bb.AlwaysOnTop = true
        bb.ResetOnSpawn = false
        bb.StudsOffset = Vector3.new(0, 2.4, 0)
        bb.Adornee = anchor
        bb.Parent = BillboardHolder

        local lbl = Instance.new("TextLabel")
        lbl.Name = "Label"
        lbl.Size = UDim2.fromScale(1, 1)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.TextStrokeTransparency = 0.2
        lbl.TextStrokeColor3 = Color3.fromRGB(12, 12, 16)
        lbl.TextWrapped = false
        lbl.Parent = bb

        entry = {
            Gui = bb,
            Label = lbl,
            Category = category
        }
        ESPCache[model] = entry
    elseif entry.Gui.Adornee ~= anchor then
        entry.Gui.Adornee = anchor
    end

    return entry
end

--// Bersihkan ESP yang model atau parent-nya sudah hilang
local function PruneESPCache()
    for model, entry in pairs(ESPCache) do
        local validModel = model and model.Parent ~= nil
        local validAdornee = entry.Gui and entry.Gui.Adornee and entry.Gui.Adornee.Parent ~= nil
        if not validModel or not validAdornee then
            if entry.Gui then
                entry.Gui:Destroy()
            end
            ESPCache[model] = nil
        end
    end
end

--// Terapkan ukuran teks sesuai mode FixedSize / Scale
local function ApplyTextSize(entry, sizePx)
    if ESPConfig.FixedSize then
        entry.Gui.Size = UDim2.new(0, 280, 0, sizePx + 12)
        entry.Label.TextScaled = false
        entry.Label.TextSize = sizePx
    else
        entry.Gui.Size = UDim2.new(0, 200, 0, 44)
        entry.Label.TextScaled = true
    end
end

--// Render Loop Utama
local RenderConn
RenderConn = RunService.RenderStepped:Connect(function()
    if not ScreenGui.Parent then
        RenderConn:Disconnect()
        return
    end

    PruneESPCache()

    local myChar = LocalPlayer.Character
    local myRoot = myChar and GetAnchorPart(myChar)
    local origin = myRoot and myRoot.Position or Camera.CFrame.Position

    -- 1. Player ESP
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local char = plr.Character
            local hum = char:FindFirstChildOfClass("Humanoid")
            local anchor = GetAnchorPart(char)

            if anchor and hum and hum.Health > 0 then
                local entry = EnsureBillboard(char, "Player")
                if entry then
                    local dist = (anchor.Position - origin).Magnitude
                    local teamPass = (not ESPConfig.TeamCheck) or (plr.Team ~= LocalPlayer.Team)
                    local show = ESPConfig.Enabled and ESPConfig.ESPPlayers and teamPass and (dist <= ESPConfig.MaxDistance)

                    entry.Gui.Enabled = show
                    if show then
                        ApplyTextSize(entry, ESPConfig.PlayerSize)
                        entry.Label.TextColor3 = ESPConfig.PlayerColor

                        local nameStr = (plr.DisplayName ~= plr.Name)
                            and (plr.DisplayName .. " (@" .. plr.Name .. ")")
                            or plr.Name

                        if ESPConfig.ShowInfo then
                            entry.Label.Text = string.format("[%dm] %s • %d HP", math.floor(dist), nameStr, math.floor(hum.Health))
                        else
                            entry.Label.Text = nameStr
                        end
                    end
                end
            end
        end
    end

    -- 2. Pet & Guard ESP
    for model, category in pairs(TrackedEntities) do
        if model and model.Parent then
            local anchor = GetAnchorPart(model)
            local hum = model:FindFirstChildOfClass("Humanoid")

            if anchor and (not hum or hum.Health > 0) then
                local entry = EnsureBillboard(model, category)
                if entry then
                    local dist = (anchor.Position - origin).Magnitude
                    local catEnabled = (category == "Guard" and ESPConfig.ESPGuards) or (category == "Pet" and ESPConfig.ESPPets)
                    local show = ESPConfig.Enabled and catEnabled and (dist <= ESPConfig.MaxDistance)

                    entry.Gui.Enabled = show
                    if show then
                        local isGuard = (category == "Guard")
                        local sizePx = isGuard and ESPConfig.GuardSize or ESPConfig.PetSize
                        local colorVal = isGuard and ESPConfig.GuardColor or ESPConfig.PetColor

                        ApplyTextSize(entry, sizePx)
                        entry.Label.TextColor3 = colorVal

                        local tag = isGuard and "GUARD" or "PET"
                        local hpPart = (hum and ESPConfig.ShowInfo) and string.format(" • %d HP", math.floor(hum.Health)) or ""
                        local distPart = ESPConfig.ShowInfo and string.format("[%dm] ", math.floor(dist)) or ""

                        entry.Label.Text = string.format("%s[%s] %s%s", distPart, tag, model.Name, hpPart)
                    end
                end
            end
        end
    end
end)

--// ==========================================
--// PANEL KONTROL GAYA CHILLI HUB (DARK MODERN)
--// ==========================================
local Panel = Instance.new("Frame")
Panel.Name = "ChilliESP_Panel"
Panel.Size = UDim2.new(0, 246, 0, 256)
Panel.Position = UDim2.new(0, 18, 0.5, -128)
Panel.BackgroundColor3 = Color3.fromRGB(16, 17, 22)
Panel.BackgroundTransparency = 0.08
Panel.BorderSizePixel = 0
Panel.Active = true
Panel.Draggable = true
Panel.Parent = ScreenGui

Instance.new("UICorner", Panel).CornerRadius = UDim.new(0, 12)
local border = Instance.new("UIStroke", Panel)
border.Color = Color3.fromRGB(239, 68, 68)
border.Transparency = 0.55
border.Thickness = 1

local Header = Instance.new("TextLabel", Panel)
Header.Size = UDim2.new(1, -24, 0, 34)
Header.Position = UDim2.new(0, 12, 0, 4)
Header.BackgroundTransparency = 1
Header.Font = Enum.Font.GothamBold
Header.Text = "CHILLI ESP // MODERN [Q]"
Header.TextColor3 = Color3.fromRGB(248, 113, 113)
Header.TextSize = 13
Header.TextXAlignment = Enum.TextXAlignment.Left

local function MakeToggle(labelText, yPos, defaultVal, onToggle)
    local btn = Instance.new("TextButton", Panel)
    btn.Size = UDim2.new(1, -24, 0, 27)
    btn.Position = UDim2.new(0, 12, 0, yPos)
    btn.BackgroundColor3 = defaultVal and Color3.fromRGB(185, 28, 28) or Color3.fromRGB(30, 32, 42)
    btn.Font = Enum.Font.GothamSemibold
    btn.Text = labelText .. ": " .. (defaultVal and "ON" or "OFF")
    btn.TextColor3 = Color3.fromRGB(244, 244, 245)
    btn.TextSize = 12
    btn.AutoButtonColor = false
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    local state = defaultVal
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.BackgroundColor3 = state and Color3.fromRGB(185, 28, 28) or Color3.fromRGB(30, 32, 42)
        btn.Text = labelText .. ": " .. (state and "ON" or "OFF")
        onToggle(state)
    end)
end

local function MakeStepper(labelPrefix, yPos, getVal, setVal)
    local lbl = Instance.new("TextLabel", Panel)
    lbl.Size = UDim2.new(0.58, 0, 0, 26)
    lbl.Position = UDim2.new(0, 12, 0, yPos)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamMedium
    lbl.Text = labelPrefix .. ": " .. tostring(getVal())
    lbl.TextColor3 = Color3.fromRGB(212, 212, 216)
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left

    local function StepBtn(sym, xOff, delta)
        local b = Instance.new("TextButton", Panel)
        b.Size = UDim2.new(0, 30, 0, 24)
        b.Position = UDim2.new(1, xOff, 0, yPos + 1)
        b.BackgroundColor3 = Color3.fromRGB(39, 42, 56)
        b.Font = Enum.Font.GothamBold
        b.Text = sym
        b.TextColor3 = Color3.fromRGB(255, 255, 255)
        b.TextSize = 13
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)

        b.MouseButton1Click:Connect(function()
            local nextVal = math.clamp(getVal() + delta, 10, 28)
            setVal(nextVal)
            lbl.Text = labelPrefix .. ": " .. tostring(nextVal)
        end)
    end

    StepBtn("-", -76, -2)
    StepBtn("+", -42, 2)
end

MakeToggle("Player ESP", 42, ESPConfig.ESPPlayers, function(v) ESPConfig.ESPPlayers = v end)
MakeToggle("Guard ESP", 74, ESPConfig.ESPGuards, function(v) ESPConfig.ESPGuards = v end)
MakeToggle("Pet ESP", 106, ESPConfig.ESPPets, function(v) ESPConfig.ESPPets = v end)
MakeToggle("Fixed Text Size", 138, ESPConfig.FixedSize, function(v) ESPConfig.FixedSize = v end)

MakeStepper("Player Size", 174, function() return ESPConfig.PlayerSize end, function(v) ESPConfig.PlayerSize = v end)
MakeStepper("Entity Size", 206, function() return ESPConfig.GuardSize end, function(v)
    ESPConfig.GuardSize = v
    ESPConfig.PetSize = v
end)

--// Toggle Global via Keybind (Q)
local IsTyping = false
UserInputService.TextBoxFocused:Connect(function() IsTyping = true end)
UserInputService.TextBoxFocusReleased:Connect(function() IsTyping = false end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed and not IsTyping and input.KeyCode == ESPConfig.ToggleKey then
        ESPConfig.Enabled = not ESPConfig.Enabled
        Header.Text = ESPConfig.Enabled and "CHILLI ESP // MODERN [Q]" or "CHILLI ESP // PAUSED [Q]"
        Header.TextColor3 = ESPConfig.Enabled and Color3.fromRGB(248, 113, 113) or Color3.fromRGB(161, 161, 170)
    end
end)