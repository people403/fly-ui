--[[
    ====================================================================
    LOOPXCODE UI LIBRARY — FULL DARK MODE & ALL-DRAGGABLE ROBLOX LUAU
    Fitur Utama:
      1. Tema Hitam Obsidian / Dark Mode Modern
      2. FPS & Ping HUD Pill -> BISA DIGESER BEBAS (Draggable)
      3. Quick Bar 1 (Expandable + Garis Putih Bawah) -> BISA DIGESER BEBAS
      4. Floating Logo LoopXCode -> BISA DIGESER & KLIK UNTUK MINIMIZE/OPEN
      5. Main Window 3-Kolom LoopXCode -> BISA DIGESER LEWAT HEADER
    ====================================================================
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Stats = game:GetService("Stats")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local USE_EXTERNAL_UI = true

-- Safe GUI Parent (Mendukung Executor gethui / CoreGui / PlayerGui)
local function GetSafeGuiParent()
    local ok, res = pcall(function()
        return gethui and gethui() or CoreGui
    end)
    if ok and res then return res end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local ParentGui = GetSafeGuiParent()
if ParentGui:FindFirstChild("LoopXCodeUI") then
    ParentGui.LoopXCodeUI:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "LoopXCodeUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = ParentGui

-- Helper: Border Stroke
local function AddStroke(obj, thickness, color, transparency)
    local s = Instance.new("UIStroke")
    s.Thickness = thickness or 1.5
    s.Color = color or Color3.fromRGB(39, 39, 42)
    s.Transparency = transparency or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = obj
    return s
end

-- Helper: Text Outline Stroke
local function AddTextStroke(txt, thickness)
    local s = Instance.new("UIStroke")
    s.Thickness = thickness or 1.4
    s.Color = Color3.fromRGB(0, 0, 0)
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
    s.Parent = txt
    return s
end

-- =====================================================================
-- UNIVERSAL DRAG SYSTEM (Smooth Drag + Deteksi Klik vs Geser)
-- =====================================================================
local function MakeDraggable(dragHandle, targetFrame, onClickCallback)
    local dragging = false
    local dragStart, startPos
    local movedDistance = 0

    dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = targetFrame.Position
            movedDistance = 0

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    -- Jika gerakan kurang dari 6px, anggap sebagai KLIK biasa
                    if movedDistance < 6 and onClickCallback then
                        onClickCallback()
                    end
                end
            end)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            movedDistance = delta.Magnitude
            targetFrame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
end

-- =====================================================================
-- 1. FPS & PING HUD PILL (BISA DIGESER BEBAS)
-- =====================================================================
local StatsPill = Instance.new("Frame")
StatsPill.Name = "LoopXCode_FPS_Ping"
StatsPill.Size = UDim2.new(0, 175, 0, 36)
StatsPill.Position = UDim2.new(0, 18, 0, 14)
StatsPill.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
StatsPill.BackgroundTransparency = 0.1
StatsPill.Parent = ScreenGui
Instance.new("UICorner", StatsPill).CornerRadius = UDim.new(1, 0)
AddStroke(StatsPill, 1.5, Color3.fromRGB(63, 63, 70), 0)

local StatsLabel = Instance.new("TextLabel")
StatsLabel.Size = UDim2.new(1, 0, 1, 0)
StatsLabel.BackgroundTransparency = 1
StatsLabel.RichText = true
StatsLabel.Font = Enum.Font.GothamBold
StatsLabel.TextSize = 14
StatsLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
StatsLabel.Text = '<font color="#FACC15">74</font> <font color="#A1A1AA">FPS</font>  |  <font color="#FACC15">95</font> <font color="#A1A1AA">ms</font>'
StatsLabel.Parent = StatsPill

-- Aktifkan Drag pada FPS & Ping Pill
MakeDraggable(StatsPill, StatsPill)

-- Update FPS & Ping secara real-time
local frames, lastTick = 0, tick()
RunService.RenderStepped:Connect(function()
    frames += 1
    if tick() - lastTick >= 0.5 then
        local fps = math.floor(frames / (tick() - lastTick))
        local ping = 60
        pcall(function()
            ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
        end)
        StatsLabel.Text = string.format(
            '<font color="#FACC15">%d</font> <font color="#A1A1AA">FPS</font>  |  <font color="#FACC15">%d</font> <font color="#A1A1AA">ms</font>',
            fps, ping
        )
        frames = 0
        lastTick = tick()
    end
end)

-- =====================================================================
-- 2. QUICK BAR 1 (BISA DIGESER BEBAS + EXPANDABLE)
-- =====================================================================
local QuickBarFrame = Instance.new("Frame")
QuickBarFrame.Name = "LoopXCode_QuickBar1"
QuickBarFrame.Size = UDim2.new(0, 205, 0, 36)
QuickBarFrame.Position = UDim2.new(0, 205, 0, 14)
QuickBarFrame.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
QuickBarFrame.BackgroundTransparency = 0.08
QuickBarFrame.Parent = ScreenGui
Instance.new("UICorner", QuickBarFrame).CornerRadius = UDim.new(0, 6)
AddStroke(QuickBarFrame, 1.5, Color3.fromRGB(63, 63, 70), 0)

local QuickBarTitle = Instance.new("TextLabel")
QuickBarTitle.Size = UDim2.new(1, -34, 1, -3)
QuickBarTitle.Position = UDim2.new(0, 12, 0, 0)
QuickBarTitle.BackgroundTransparency = 1
QuickBarTitle.Font = Enum.Font.FredokaOne
QuickBarTitle.TextSize = 15
QuickBarTitle.TextXAlignment = Enum.TextXAlignment.Left
QuickBarTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
QuickBarTitle.Text = "Quick Bar 1"
QuickBarTitle.Parent = QuickBarFrame
AddTextStroke(QuickBarTitle, 1.4)

local QuickChevron = Instance.new("TextLabel")
QuickChevron.Size = UDim2.new(0, 24, 1, -3)
QuickChevron.Position = UDim2.new(1, -28, 0, 0)
QuickChevron.BackgroundTransparency = 1
QuickChevron.Font = Enum.Font.GothamBold
QuickChevron.TextSize = 14
QuickChevron.TextColor3 = Color3.fromRGB(255, 255, 255)
QuickChevron.Text = "^"
QuickChevron.Parent = QuickBarFrame

-- Garis Putih Tebal di Bawah Quick Bar 1
local WhiteAccentLine = Instance.new("Frame")
WhiteAccentLine.Size = UDim2.new(1, 0, 0, 3)
WhiteAccentLine.Position = UDim2.new(0, 0, 1, -3)
WhiteAccentLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
WhiteAccentLine.BorderSizePixel = 0
WhiteAccentLine.Parent = QuickBarFrame

-- Drawer Shortcut di bawah Quick Bar 1
local QuickDrawer = Instance.new("Frame")
QuickDrawer.Size = UDim2.new(1, 0, 0, 74)
QuickDrawer.Position = UDim2.new(0, 0, 1, 6)
QuickDrawer.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
QuickDrawer.Visible = false
QuickDrawer.Parent = QuickBarFrame
Instance.new("UICorner", QuickDrawer).CornerRadius = UDim.new(0, 6)
AddStroke(QuickDrawer, 1.5, Color3.fromRGB(39, 39, 42), 0)

local QuickGrid = Instance.new("UIGridLayout")
QuickGrid.CellSize = UDim2.new(0.46, 0, 0, 28)
QuickGrid.CellPadding = UDim2.new(0.04, 0, 0, 6)
QuickGrid.HorizontalAlignment = Enum.HorizontalAlignment.Center
QuickGrid.VerticalAlignment = Enum.VerticalAlignment.Center
QuickGrid.Parent = QuickDrawer

for _, shortcutName in ipairs({"Auto Steal", "Speed x2", "Anti-AFK", "Deliver"}) do
    local sBtn = Instance.new("TextButton")
    sBtn.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
    sBtn.Font = Enum.Font.GothamBold
    sBtn.TextSize = 11
    sBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    sBtn.Text = shortcutName
    sBtn.Parent = QuickDrawer
    Instance.new("UICorner", sBtn).CornerRadius = UDim.new(0, 4)
    AddStroke(sBtn, 1, Color3.fromRGB(63, 63, 70), 0)
end

local isQuickOpen = false
-- Bisa Digeser + Klik untuk Buka/Tutup Drawer
MakeDraggable(QuickBarFrame, QuickBarFrame, function()
    isQuickOpen = not isQuickOpen
    QuickDrawer.Visible = isQuickOpen
    QuickChevron.Text = isQuickOpen and "v" or "^"
end)

-- =====================================================================
-- 3. FLOATING LOGO LOOPXCODE (BISA DIGESER + KLIK UNTUK BUKA/TUTUP UI)
-- =====================================================================
local LogoToggleBtn = Instance.new("Frame")
LogoToggleBtn.Name = "LoopXCode_FloatingLogo"
LogoToggleBtn.Size = UDim2.new(0, 54, 0, 54)
LogoToggleBtn.Position = UDim2.new(0, 18, 1, -74)
LogoToggleBtn.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
LogoToggleBtn.Parent = ScreenGui
Instance.new("UICorner", LogoToggleBtn).CornerRadius = UDim.new(0, 14)
AddStroke(LogoToggleBtn, 1.8, Color3.fromRGB(82, 82, 91), 0)

local LogoText = Instance.new("TextLabel")
LogoText.Size = UDim2.new(1, 0, 1, 0)
LogoText.BackgroundTransparency = 1
LogoText.Font = Enum.Font.FredokaOne
LogoText.TextSize = 18
LogoText.TextColor3 = Color3.fromRGB(255, 255, 255)
LogoText.Text = "LX"
LogoText.Parent = LogoToggleBtn
AddTextStroke(LogoText, 1.4)

-- =====================================================================
-- 4. MAIN 3-COLUMN "LOOPXCODE" WINDOW (DARK MODE & DRAGGABLE)
-- =====================================================================
local HubContainer = Instance.new("Frame")
HubContainer.Name = "LoopXCode_MainHub"
HubContainer.Size = UDim2.new(0, 740, 0, 370)
HubContainer.Position = UDim2.new(0.5, -370, 0.5, -185)
HubContainer.BackgroundTransparency = 1
HubContainer.Parent = ScreenGui

local isHubOpen = true
local function SetHubVisible(state)
    isHubOpen = state
    HubContainer.Visible = state
end

-- Hubungkan Logo Floating: Geser untuk pindah posisi, Klik untuk buka/tutup Hub
MakeDraggable(LogoToggleBtn, LogoToggleBtn, function()
    SetHubVisible(not isHubOpen)
end)

-- Center Window
local CenterWindow = Instance.new("Frame")
CenterWindow.Size = UDim2.new(0, 480, 1, 0)
CenterWindow.Position = UDim2.new(0.5, -240, 0, 0)
CenterWindow.BackgroundColor3 = Color3.fromRGB(9, 9, 12)
CenterWindow.BackgroundTransparency = 0.08
CenterWindow.ClipsDescendants = true
CenterWindow.Parent = HubContainer
Instance.new("UICorner", CenterWindow).CornerRadius = UDim.new(0, 8)
AddStroke(CenterWindow, 1.8, Color3.fromRGB(39, 39, 42), 0)

-- Dark Obsidian Header Bar
local HeaderBar = Instance.new("Frame")
HeaderBar.Size = UDim2.new(1, 0, 0, 38)
HeaderBar.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
HeaderBar.BorderSizePixel = 0
HeaderBar.Parent = CenterWindow
AddStroke(HeaderBar, 1.5, Color3.fromRGB(39, 39, 42), 0)

-- Aktifkan Drag Main Window melalui HeaderBar
MakeDraggable(HeaderBar, HubContainer)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, 0, 1, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Font = Enum.Font.FredokaOne
TitleLabel.TextSize = 18
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.Text = "LoopXCode"
TitleLabel.Parent = HeaderBar
AddTextStroke(TitleLabel, 1.6)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 24, 0, 24)
CloseBtn.Position = UDim2.new(1, -30, 0.5, -12)
CloseBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
CloseBtn.Font = Enum.Font.GothamBlack
CloseBtn.TextSize = 12
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Text = "X"
CloseBtn.Parent = HeaderBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 4)
AddStroke(CloseBtn, 1, Color3.fromRGB(63, 63, 70), 0)
CloseBtn.MouseButton1Click:Connect(function()
    SetHubVisible(false)
end)

-- Scrolling Content Area
local ContentScroll = Instance.new("ScrollingFrame")
ContentScroll.Size = UDim2.new(1, -16, 1, -84)
ContentScroll.Position = UDim2.new(0, 8, 0, 44)
ContentScroll.BackgroundTransparency = 1
ContentScroll.ScrollBarThickness = 4
ContentScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
ContentScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
ContentScroll.Parent = CenterWindow

local ContentLayout = Instance.new("UIListLayout")
ContentLayout.Padding = UDim.new(0, 6)
ContentLayout.SortOrder = Enum.SortOrder.LayoutOrder
ContentLayout.Parent = ContentScroll

-- Bottom Search Filter
local SearchBar = Instance.new("TextBox")
SearchBar.Size = UDim2.new(1, -72, 0, 26)
SearchBar.Position = UDim2.new(0, 56, 1, -32)
SearchBar.BackgroundColor3 = Color3.fromRGB(7, 7, 10)
SearchBar.Font = Enum.Font.GothamMedium
SearchBar.TextSize = 12
SearchBar.TextColor3 = Color3.fromRGB(255, 255, 255)
SearchBar.PlaceholderText = "Filter features..."
SearchBar.Text = ""
SearchBar.TextXAlignment = Enum.TextXAlignment.Left
SearchBar.Parent = CenterWindow
Instance.new("UICorner", SearchBar).CornerRadius = UDim.new(0, 4)
AddStroke(SearchBar, 1, Color3.fromRGB(39, 39, 42), 0)

local SearchLabel = Instance.new("TextLabel")
SearchLabel.Size = UDim2.new(0, 46, 0, 26)
SearchLabel.Position = UDim2.new(0, 8, 1, -32)
SearchLabel.BackgroundTransparency = 1
SearchLabel.Font = Enum.Font.GothamBold
SearchLabel.TextSize = 11
SearchLabel.TextColor3 = Color3.fromRGB(200, 200, 210)
SearchLabel.Text = "Search"
SearchLabel.Parent = CenterWindow

-- Component Builders (Toggle, Dropdown, Dark Side Columns)
local FeatureRows = {}

local function AddToggle(name, defaultState, callback)
    local Row = Instance.new("Frame")
    Row.Size = UDim2.new(1, -6, 0, 34)
    Row.BackgroundColor3 = Color3.fromRGB(17, 17, 22)
    Row.Parent = ContentScroll
    Instance.new("UICorner", Row).CornerRadius = UDim.new(0, 5)
    AddStroke(Row, 1.2, Color3.fromRGB(34, 34, 42), 0)

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -70, 1, 0)
    Label.Position = UDim2.new(0, 12, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Font = Enum.Font.FredokaOne
    Label.TextSize = 14
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.TextColor3 = Color3.fromRGB(255, 255, 255)
    Label.Text = name
    Label.Parent = Row
    AddTextStroke(Label, 1.2)

    local SwitchBg = Instance.new("TextButton")
    SwitchBg.Size = UDim2.new(0, 46, 0, 22)
    SwitchBg.Position = UDim2.new(1, -56, 0.5, -11)
    SwitchBg.BackgroundColor3 = Color3.fromRGB(9, 9, 12)
    SwitchBg.Text = ""
    SwitchBg.Parent = Row
    Instance.new("UICorner", SwitchBg).CornerRadius = UDim.new(0, 4)
    AddStroke(SwitchBg, 1.2, Color3.fromRGB(50, 50, 60), 0)

    local Knob = Instance.new("Frame")
    Knob.Size = UDim2.new(0, 16, 0, 16)
    Knob.Position = defaultState and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
    Knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Knob.Parent = SwitchBg
    Instance.new("UICorner", Knob).CornerRadius = UDim.new(0, 3)

    local state = defaultState
    local function setState(value, silent)
        state = value
        TweenService:Create(Knob, TweenInfo.new(0.15), {
            Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8),
            BackgroundColor3 = state and Color3.fromRGB(74, 222, 128) or Color3.fromRGB(255, 255, 255)
        }):Play()
        if not silent and callback then callback(state) end
    end

    SwitchBg.MouseButton1Click:Connect(function()
        setState(not state)
    end)

    table.insert(FeatureRows, { Frame = Row, Name = string.lower(name) })
    return { Set = setState, Button = SwitchBg }
end

local function AddDropdown(name, options, defaultText, callback)
    local Row = Instance.new("Frame")
    Row.Size = UDim2.new(1, -6, 0, 34)
    Row.BackgroundColor3 = Color3.fromRGB(17, 17, 22)
    Row.Parent = ContentScroll
    Instance.new("UICorner", Row).CornerRadius = UDim.new(0, 5)
    AddStroke(Row, 1.2, Color3.fromRGB(34, 34, 42), 0)

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.55, 0, 1, 0)
    Label.Position = UDim2.new(0, 12, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Font = Enum.Font.FredokaOne
    Label.TextSize = 14
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.TextColor3 = Color3.fromRGB(255, 255, 255)
    Label.Text = name
    Label.Parent = Row
    AddTextStroke(Label, 1.2)

    local DropBtn = Instance.new("TextButton")
    DropBtn.Size = UDim2.new(0, 125, 0, 24)
    DropBtn.Position = UDim2.new(1, -133, 0.5, -12)
    DropBtn.BackgroundColor3 = Color3.fromRGB(9, 9, 12)
    DropBtn.Font = Enum.Font.GothamBold
    DropBtn.TextSize = 11
    DropBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    DropBtn.Text = defaultText .. "  v"
    DropBtn.Parent = Row
    Instance.new("UICorner", DropBtn).CornerRadius = UDim.new(0, 4)
    AddStroke(DropBtn, 1.2, Color3.fromRGB(50, 50, 60), 0)

    local idx = 1
    DropBtn.MouseButton1Click:Connect(function()
        idx = (idx % #options) + 1
        DropBtn.Text = options[idx] .. "  v"
        if callback then callback(options[idx]) end
    end)

    table.insert(FeatureRows, { Frame = Row, Name = string.lower(name) })
end

local function AddButton(name, callback)
    local Row = Instance.new("Frame")
    Row.Size = UDim2.new(1, -6, 0, 34)
    Row.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
    Row.Parent = ContentScroll
    Instance.new("UICorner", Row).CornerRadius = UDim.new(0, 5)
    AddStroke(Row, 1.2, Color3.fromRGB(44, 44, 54), 0)

    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, -16, 1, -8)
    Btn.Position = UDim2.new(0, 8, 0, 4)
    Btn.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
    Btn.Font = Enum.Font.FredokaOne
    Btn.TextSize = 12
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.Text = name
    Btn.Parent = Row
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 4)
    AddStroke(Btn, 1, Color3.fromRGB(74, 222, 128), 0.35)

    Btn.MouseButton1Click:Connect(function()
        TweenService:Create(Btn, TweenInfo.new(0.08), {
            BackgroundColor3 = Color3.fromRGB(45, 75, 60)
        }):Play()
        task.delay(0.14, function()
            pcall(function()
                TweenService:Create(Btn, TweenInfo.new(0.12), {
                    BackgroundColor3 = Color3.fromRGB(28, 28, 36)
                }):Play()
            end)
        end)
        task.spawn(function()
            if callback then callback() end
        end)
    end)

    table.insert(FeatureRows, { Frame = Row, Name = string.lower(name) })
end

SearchBar:GetPropertyChangedSignal("Text"):Connect(function()
    local q = string.lower(SearchBar.Text)
    for _, item in ipairs(FeatureRows) do
        item.Frame.Visible = (q == "" or string.find(item.Name, q, 1, true) ~= nil)
    end
end)

local function BuildDarkSideColumn(tabs, xOffset)
    local Col = Instance.new("Frame")
    Col.Size = UDim2.new(0, 118, 1, 0)
    Col.Position = UDim2.new(0, xOffset, 0, 0)
    Col.BackgroundTransparency = 1
    Col.Parent = HubContainer

    local Layout = Instance.new("UIListLayout")
    Layout.Padding = UDim.new(0, 6)
    Layout.VerticalAlignment = Enum.VerticalAlignment.Center
    Layout.Parent = Col

    for _, tabName in ipairs(tabs) do
        local Btn = Instance.new("TextButton")
        Btn.Size = UDim2.new(1, 0, 0, 34)
        Btn.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
        Btn.Font = Enum.Font.FredokaOne
        Btn.TextSize = 14
        Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        Btn.Text = tabName
        Btn.Parent = Col
        Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 6)
        AddStroke(Btn, 1.4, Color3.fromRGB(48, 48, 56), 0)
        AddTextStroke(Btn, 1.3)
    end
end

BuildDarkSideColumn({"Farm", "Event", "Player", "Predictor", "Server", "Misc", "Auto Hop"}, 0)
BuildDarkSideColumn({"Admin Abuse", "Discord", "About Me", "Quick & Keys", "Settings", "Config"}, 622)

-- =====================================================================
-- 4b. AUTO STEAL — ground eggs, map selector, instant safe-zone extraction.
--     Engine only; controls are wired in section 4c / section 6.
-- =====================================================================
local RepStorage = game:GetService("ReplicatedStorage")
local WS = game:GetService("Workspace")
local Remotes = RepStorage:WaitForChild("Remotes")
local ConfigFolder = RepStorage:WaitForChild("Configs")
local CS = game:GetService("CollectionService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local DangerZones = RepStorage:WaitForChild("DangerZones")
local LassoFolder = Remotes:WaitForChild("Lasso")
local GameFolder = Remotes:WaitForChild("Game")

local LC = require(ConfigFolder:WaitForChild("LassoConfig"))
local SC = require(ConfigFolder:WaitForChild("StrengthConfig"))
local AC = require(ConfigFolder:WaitForChild("AnimalsConfig"))
local EC = require(ConfigFolder:WaitForChild("EggsConfig"))

local R_STEAL = {
    Throw           = LassoFolder:WaitForChild("Throw"),
    Reel            = LassoFolder:WaitForChild("Reel"),
    Release         = LassoFolder:WaitForChild("Release"),
    Result          = LassoFolder:WaitForChild("Result"),
    TeleportRequest = GameFolder:WaitForChild("TeleportRequest"),
    EggSecured      = GameFolder:WaitForChild("EggSecured"),
    RidePet         = GameFolder:WaitForChild("RidePet"),
}

local ALL_RARITIES = {
    "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic",
    "Primordial", "Ethereal", "Transcendent", "Celestial", "Divine",
    "Astral", "Infinite", "Omega", "Eternal", "Godly", "Secret", "Exclusive"
}
local TIER_LIST = { "Any" }
for _, t in ipairs(ALL_RARITIES) do TIER_LIST[#TIER_LIST + 1] = t end
local VALUE_TIERS = { "1k", "1m", "1b", "1t" }
local VALUE_MULT = { ["1k"] = 1e3, ["1m"] = 1e6, ["1b"] = 1e9, ["1t"] = 1e12 }

local MAP_LIST = { "All" }
do
    local areas = WS:FindFirstChild("Map")
    areas = areas and areas:FindFirstChild("Areas")
    if areas then
        local seen = { All = true }
        for _, c in ipairs(areas:GetChildren()) do
            if not seen[c.Name] then
                seen[c.Name] = true
                MAP_LIST[#MAP_LIST + 1] = c.Name
            end
        end
    end
    if #MAP_LIST == 1 then
        MAP_LIST = { "All", "Forest", "Ocean", "Rainbow", "Desert", "Jungle",
            "Beach", "Farmland", "Ice", "Volcano", "CherryBlossom", "TitanTemple",
            "EnchantedForest", "Heaven", "MagmaPeaks", "CrystalCavern" }
    end
end

local StealCfg = {
    Enabled       = false,
    Busy          = false,
    TargetMap     = "All",
    FilterMode    = "All",
    EggTier       = "Any",
    Rarity        = "Any",
    CustomPet     = "",
    Priority      = "Highest Tier",
    ReelMode      = "Fast",
    TeleportAt    = 0.99,
    InstantTP     = true,
    TPOnGuardHit  = true,
    MinWeight     = 1,
    MinValue      = 1e3,
    ValueTier     = "1k",
}
pcall(function()
    getgenv().LoopXCode_StealCfg = StealCfg
    getgenv().LoopXCode_MapList = MAP_LIST
    getgenv().LoopXCode_TierList = TIER_LIST
end)

local AutoStealWindUIWindow = nil

local rank = {}
for i, name in ipairs(ALL_RARITIES) do rank[name] = i end
local function tierRank(name)
    if not name then return 0 end
    if rank[name] then return rank[name] end
    local lower = string.lower(name)
    for k, v in pairs(rank) do
        if string.lower(k) == lower then return v end
    end
    return 0
end

local function normalize(s)
    return string.lower((tostring(s or ""):gsub("%s+", "")))
end

local function lassoTierCfg()
    local ok, cfg = pcall(function()
        return LC.GetTier(LocalPlayer:GetAttribute("LassoTier") or 1)
    end)
    if ok and type(cfg) == "table" then return cfg end
    return { Range = 45, Cooldown = 0.4, ThrowSpeed = 90 }
end

local function eggRoot(model)
    if not model then return nil end
    return model:FindFirstChild("Root")
        or model.PrimaryPart
        or model:FindFirstChildWhichIsA("BasePart", true)
end

local function eggInfo(model)
    if not model then return nil end
    local uid = tonumber(model:GetAttribute("EggUid"))
    local root = eggRoot(model)
    if not uid or not root then return nil end
    local lassoed = tonumber(model:GetAttribute("LassoedBy") or 0) or 0
    local dragged = tonumber(model:GetAttribute("DraggedBy") or 0) or 0
    if lassoed ~= 0 or dragged ~= 0 then return nil end
    if model:GetAttribute("HiddenByPrivateEgg") == true then return nil end
    local map = tostring(model:GetAttribute("Biome") or model:GetAttribute("World") or "Unknown")
    local tier = tostring(model:GetAttribute("EggTier") or "Common")
    local name = tostring(model:GetAttribute("EggType") or model:GetAttribute("EggDesign") or model.Name)
    local display = tostring(model:GetAttribute("EggDisplayName") or name)
    local difficulty = tonumber(model:GetAttribute("Difficulty") or 0) or 0
    return {
        model = model, uid = uid, map = map, tier = tier, name = name,
        display = display, difficulty = difficulty, pos = root.Position,
        rarity = tier, kg = tonumber(model:GetAttribute("EggScale") or 1) or 1,
        income = tierRank(tier) * 1000,
    }
end

local function matchesFilter(info)
    if not info then return false end
    if StealCfg.TargetMap ~= "All"
        and normalize(info.map) ~= normalize(StealCfg.TargetMap) then
        return false
    end
    local mode = StealCfg.FilterMode
    if mode == "Tier" or mode == "Rarity" then
        local want = StealCfg.EggTier or StealCfg.Rarity or "Any"
        if want == "Any" then return true end
        return tierRank(info.tier) >= tierRank(want)
    end
    if mode == "Name" then
        local q = normalize(StealCfg.CustomPet)
        return q ~= "" and (normalize(info.name):find(q, 1, true) ~= nil
            or normalize(info.display):find(q, 1, true) ~= nil)
    end
    return true
end

local StealInfoParagraph = nil
local function updateStealInfo(info)
    if not StealInfoParagraph then return end
    local text = "Target: none"
    if info then
        local pet = info.name
        if info.display and info.display ~= "" and info.display ~= info.name then
            pet = string.format("%s (%s)", info.display, info.name)
        end
        text = string.format("Map: %s\nTier: %s\nEgg: %s\nUid: %s",
            tostring(info.map), tostring(info.tier), pet, tostring(info.uid))
    end
    pcall(function() StealInfoParagraph:SetDesc(text) end)
end

local function pickTarget()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    local seen = {}
    local best, bestScore = nil, -math.huge
    local function consider(model)
        local info = eggInfo(model)
        if not info or seen[info.uid] or not matchesFilter(info) then return end
        seen[info.uid] = true
        local score
        if StealCfg.Priority == "Closest Egg" then
            score = -(info.pos - root.Position).Magnitude
        else
            score = tierRank(info.tier) * 100000 + info.uid * 0.001
        end
        if score > bestScore then bestScore, best = score, info end
    end
    for _, model in ipairs(CS:GetTagged("LassoEgg")) do consider(model) end
    local ground = WS:FindFirstChild("GroundEggs")
    if ground then
        for _, model in ipairs(ground:GetChildren()) do consider(model) end
    end
    return best
end

local function ensureLasso()
    local char = LocalPlayer.Character
    if not char then return false end
    local function isLasso(tool)
        return tool:IsA("Tool") and (tool:GetAttribute("IsLasso") == true or tool.Name == "Lasso")
    end
    for _, o in ipairs(char:GetChildren()) do
        if o:IsA("Tool") and isLasso(o) then return true end
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local bag = LocalPlayer:FindFirstChildOfClass("Backpack")
    if bag then
        for _, tool in ipairs(bag:GetChildren()) do
            if isLasso(tool) then
                if hum then pcall(function() hum:EquipTool(tool) end) end
                for _ = 1, 15 do
                    if char:FindFirstChild(tool.Name) then return true end
                    task.wait(0.06)
                end
                return char:FindFirstChild(tool.Name) ~= nil
            end
        end
    end
    return false
end

local function approachTarget(rootPart, targetInfo, cfg)
    local range = math.max(8, tonumber(cfg.Range) or 45)
    local stop = math.max(4, range * (StealCfg.ReelMode == "Fast" and 0.45 or 0.6))
    for _ = 1, 1400 do
        if not StealCfg.Enabled then return false end
        local live = eggRoot(targetInfo.model)
        if not live then return false end
        targetInfo.pos = live.Position
        local current = rootPart.Position
        local delta = Vector3.new(live.Position.X - current.X, 0, live.Position.Z - current.Z)
        if delta.Magnitude <= stop then return true end
        rootPart.CFrame = CFrame.new(current + delta.Unit * 1.8)
        task.wait(0.03)
    end
    return false
end

local function stickToPet(rootPart, targetInfo, cfg)
    local live = eggRoot(targetInfo.model)
    if not (rootPart and live) then return end
    targetInfo.pos = live.Position
    local range = math.max(8, tonumber(cfg.Range) or 45)
    local keep = math.max(3, range * 0.18)
    local delta = Vector3.new(live.Position.X - rootPart.Position.X, 0,
        live.Position.Z - rootPart.Position.Z)
    if delta.Magnitude > keep then
        rootPart.CFrame = CFrame.new(Vector3.new(
            live.Position.X + delta.Unit.X * keep,
            rootPart.Position.Y,
            live.Position.Z + delta.Unit.Z * keep))
    end
end

local function safeCFrame()
    local cf = DangerZones:GetAttribute("SafeCFrame")
    if typeof(cf) == "CFrame" then return cf end
    local mn = DangerZones:GetAttribute("SafeMin")
    local mx = DangerZones:GetAttribute("SafeMax")
    if typeof(mn) == "Vector3" and typeof(mx) == "Vector3" then
        return CFrame.new((mn + mx) * 0.5 + Vector3.new(0, 4, 0))
    end
    return CFrame.new(4, 6, 29)
end

local function isSecure()
    local carrying = LocalPlayer:GetAttribute("IsCarryingEgg")
    local capturing = LocalPlayer:GetAttribute("Capturing")
    local lasso = LocalPlayer:GetAttribute("LassoState")
    return carrying ~= true
        and capturing ~= true and capturing ~= "true"
        and lasso ~= "Struggling" and lasso ~= "Throwing"
end

local function escapeToSafeZone()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return false end
    local target = safeCFrame().Position
    pcall(function()
        root.CFrame = CFrame.new(target)
    end)
    pcall(function()
        R_STEAL.TeleportRequest:FireServer("Sell")
    end)
    for i = 1, 35 do
        if isSecure() then break end
        if i % 5 == 0 then
            pcall(function()
                root.CFrame = CFrame.new(target + Vector3.new(0, 2, 0))
            end)
        end
        task.wait(0.08)
    end
    pcall(function()
        root.CFrame = CFrame.new(target + Vector3.new(0, 2, 0))
    end)
    return isSecure()
end

local lastGuardHit = tonumber(LocalPlayer:GetAttribute("GuardHit") or 0) or 0
local guardConn = LocalPlayer:GetAttributeChangedSignal("GuardHit"):Connect(function()
    local value = tonumber(LocalPlayer:GetAttribute("GuardHit") or 0) or 0
    if value <= lastGuardHit then return end
    lastGuardHit = value
    if not StealCfg.Enabled or not StealCfg.TPOnGuardHit then return end
    if LocalPlayer:GetAttribute("IsCarryingEgg") == true
        or LocalPlayer:GetAttribute("LassoState") == "Struggling" then
        task.spawn(escapeToSafeZone)
    end
end)

local function reelCapture(session, targetInfo, cfg)
    local duration = math.max(0.3, tonumber(session.Duration) or 2)
    local boost = tonumber(session.TapBoost)
        or (type(SC.Reel) == "table" and tonumber(SC.Reel.TapBoost) or 0.055)
    local started = os.clock()
    local lastFire = 0
    local taps = 0
    local limit = math.max(duration * 1.8, 2.5)
    while os.clock() - started < limit do
        if not StealCfg.Enabled then return false end
        local state = LocalPlayer:GetAttribute("LassoState")
        if state ~= "Struggling" then return true end
        if LocalPlayer:GetAttribute("KnockedDown") == true then return false end
        if os.clock() - lastFire >= 0.09 then
            lastFire = os.clock()
            taps += 1
            pcall(function() R_STEAL.Reel:FireServer() end)
        end
        if targetInfo then stickToPet(LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart"), targetInfo, cfg) end
        local elapsed = os.clock() - started
        local progress = math.max(elapsed / duration, taps * boost)
        if StealCfg.InstantTP and progress >= StealCfg.TeleportAt then
            return true
        end
        task.wait(0.02)
    end
    return true
end

local function runAutoStealOnce()
    if StealCfg.Busy then return end
    local wasCarrying = LocalPlayer:GetAttribute("IsCarryingEgg") == true
        or LocalPlayer:GetAttribute("Capturing") == true
        or LocalPlayer:GetAttribute("Capturing") == "true"
    StealCfg.Busy = true
    task.spawn(function()
        pcall(function()
            if not ensureLasso() then return end
            if wasCarrying then
                escapeToSafeZone()
                task.wait(0.25)
            end
            local target = pickTarget()
            updateStealInfo(target)
            if not target then return end

            local cfg = lassoTierCfg()
            local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if not root then return end
            if not approachTarget(root, target, cfg) then return end
            stickToPet(root, target, cfg)
            updateStealInfo(target)

            local connected, rejected, session = false, false, nil
            local conn = R_STEAL.Result:OnClientEvent(function(action, payload)
                if type(payload) ~= "table" then return end
                local uid = tonumber(payload.Uid or payload.uid)
                if uid ~= target.uid then return end
                if action == "Connected" then
                    connected = true
                    session = {
                        Uid = uid,
                        Duration = tonumber(payload.Duration) or 2,
                        TapBoost = tonumber(payload.TapBoost),
                    }
                elseif action == "Rejected" then
                    rejected = true
                end
            end)

            pcall(function() R_STEAL.Throw:FireServer(target.uid) end)
            local waitStart = os.clock()
            while not connected and not rejected and os.clock() - waitStart < 3 do
                if LocalPlayer:GetAttribute("LassoState") == "Struggling" then
                    connected = true
                    session = session or { Uid = target.uid, Duration = 3, TapBoost = 0.055 }
                    break
                end
                task.wait(0.05)
            end
            if connected and not rejected then
                reelCapture(session, target, cfg)
            end
            escapeToSafeZone()
            if conn then conn:Disconnect() end
        end)
        StealCfg.Busy = false
        if StealCfg.Enabled then
            task.delay(StealCfg.InstantTP and 0.25 or 0.6, function()
                if StealCfg.Enabled then runAutoStealOnce() end
            end)
        end
    end)
end

local function applyAutoSteal(v)
    StealCfg.Enabled = v and true or false
    if v then task.spawn(runAutoStealOnce) end
end
pcall(function() getgenv().LoopXCode_ApplyAutoSteal = applyAutoSteal end)

local function equipBestSpeed()
    local ok, data = pcall(function() return Remotes.GetData:InvokeServer() end)
    if not ok or type(data) ~= "table" then return end
    local inv = data.Inventory or data.EggInventory
    if type(inv) ~= "table" then return end
    local best, bestSpeed = nil, -1
    local function consider(pet)
        if type(pet) ~= "table" then return end
        local id = pet.id or pet.uid or pet.Id or pet.Uid
        local name = tostring(pet.name or pet.Name or pet.petName or pet.PetName or "")
        if not id then return end
        local speed = tonumber(pet.Speed or pet.speed) or 0
        if speed == 0 then
            local okCfg, cfg = pcall(function() return AC.Get(name) end)
            if okCfg and type(cfg) == "table" then speed = tonumber(cfg.Speed) or 0 end
        end
        if speed > bestSpeed then bestSpeed, best = speed, id end
    end
    for _, pet in pairs(inv) do consider(pet) end
    if best then pcall(function() R_STEAL.RidePet:FireServer(best) end) end
end
pcall(function() getgenv().LoopXCode_EquipBestSpeed = equipBestSpeed end)

if type(STATE) == "table" and type(STATE.onCleanup) == "function" then
    STATE.onCleanup(function()
        StealCfg.Enabled = false
        StealCfg.Busy = false
        pcall(function() guardConn:Disconnect() end)
        if AutoStealWindUIWindow then
            pcall(function() AutoStealWindUIWindow:Destroy() end)
            pcall(function()
                local gui = AutoStealWindUIWindow.GetScreenGui and AutoStealWindUIWindow:GetScreenGui()
                if gui then gui:Destroy() end
            end)
            AutoStealWindUIWindow = nil
        end
    end)
end

-- =====================================================================
-- 5. SKIP TUTORIAL + ESP — ported from ContohESP
--    No notification labels. No debug prints. No database dump.
-- =====================================================================
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera
local genv = (type(getgenv) == "function") and getgenv() or _G

-- Remove debug globals left by the previous build.
genv["LoopXCode_SkipTutorial"] = nil
genv["LoopXCode_SkipTutorial_Run"] = nil
genv["LoopXCode_PetGuardESP"] = nil
genv["LoopXCode_PrintDatabase"] = nil
genv["LoopXCode_ESP_Stop"] = nil
genv["LoopXCode_AutoTutorial"] = nil
genv["LoopXCode_AutoTutorial_RunTest"] = nil
genv["LoopXCode_AutoTutorial_SelfTest"] = nil
genv["LoopXCode_AutoTutorial_Stop"] = nil

local TutorialRemote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Tutorial")
local TutorialSteps = require(ReplicatedStorage:WaitForChild("Module"):WaitForChild("TutorialSteps"))

local function serverAccepted(value)
    if type(value) ~= "table" then return value == true end
    if value.ok ~= nil then return value.ok == true end
    if value.success ~= nil then return value.success == true end
    return true
end

local function tutorialState()
    local step = LocalPlayer:GetAttribute("TutorialStep") or 0
    local id = "DONE"
    if step > 0 then
        local entry = TutorialSteps.List[step]
        id = entry and entry.id or "?"
    end
    return step, id
end

local SkipTutorial = {}

function SkipTutorial.Run()
    local step, id = tutorialState()
    local ok, result = pcall(function()
        return TutorialRemote:InvokeServer("skip")
    end)

    if (not ok or not serverAccepted(result)) and step > 0 then
        pcall(function()
            return TutorialRemote:InvokeServer("uidone", id)
        end)
    end
end
pcall(function() getgenv().LoopXCode_SkipTutorial = SkipTutorial end)

-- =====================================================================
-- ContohESP core — BillboardGui labels, no drawing cache, no debug UI
-- =====================================================================
local ESPConfig = {
    Enabled = true,
    MaxDistance = 1500,
    FixedSize = true,
    ShowInfo = true,

    ESPPlayers = false,
    ESPGuards = false,
    ESPPets = false,

    PlayerSize = 14,
    GuardSize = 13,
    PetSize = 13,

    PlayerColor = Color3.fromRGB(255, 92, 40),
    GuardColor = Color3.fromRGB(251, 191, 36),
    PetColor = Color3.fromRGB(56, 189, 248),

    TargetFolders = { "PetsGame", "Guardians", "Pets", "Guards", "NPCs", "Enemies", "Mobs" }
}
pcall(function() getgenv().LoopXCode_ESPConfig = ESPConfig end)

local BillboardHolder = Instance.new("Folder")
BillboardHolder.Name = "LoopXCode_ESP_Holder"
BillboardHolder.Parent = ParentGui

local ESPCache = {}
local TrackedEntities = {}

local function GetAnchorPart(model)
    if not model or not model.Parent then return nil end
    if model:IsA("BasePart") then return model end
    return model:FindFirstChild("RootPart")
        or model:FindFirstChild("Head")
        or model:FindFirstChild("HumanoidRootPart")
        or model.PrimaryPart
        or model:FindFirstChildWhichIsA("BasePart", true)
end

local function ClassifyEntity(model)
    if not model or not model:IsA("Model") then return nil end
    if Players:GetPlayerFromCharacter(model) then return "Player" end

    if model:GetAttribute("Guardian") == true or model:GetAttribute("Boss") then
        return "Guard"
    end
    if model:GetAttribute("PetName") then
        return "Pet"
    end

    local lowerName = string.lower(model.Name)
    local parentName = model.Parent and string.lower(model.Parent.Name) or ""
    local hum = model:FindFirstChildOfClass("Humanoid")

    if string.find(lowerName, "guard")
        or string.find(parentName, "guard")
        or string.find(lowerName, "enemy")
        or string.find(parentName, "enemy") then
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

task.spawn(function()
    while BillboardHolder.Parent do
        local found = {}

        for _, folderName in ipairs(ESPConfig.TargetFolders) do
            local folder = Workspace:FindFirstChild(folderName)
            if folder then
                for _, desc in ipairs(folder:GetDescendants()) do
                    local cat = ClassifyEntity(desc)
                    if cat then
                        found[desc] = cat
                    end
                end
            end
        end

        for _, child in ipairs(Workspace:GetChildren()) do
            local cat = ClassifyEntity(child)
            if cat then
                found[child] = cat
            end
        end

        TrackedEntities = found
        task.wait(1.5)
    end
end)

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

local function ApplyTextSize(entry, sizePx)
    if ESPConfig.FixedSize then
        entry.Gui.Size = UDim2.new(0, 340, 0, sizePx + 12)
        entry.Label.TextScaled = false
        entry.Label.TextSize = sizePx
    else
        entry.Gui.Size = UDim2.new(0, 240, 0, 44)
        entry.Label.TextScaled = true
    end
end

local function joinInfo(parts)
    local out = {}
    for _, value in ipairs(parts) do
        if value ~= nil and tostring(value) ~= "" then
            table.insert(out, tostring(value))
        end
    end
    return table.concat(out, " • ")
end

local function EntityText(model, category, dist)
    if category == "Player" then
        local plr = Players:GetPlayerFromCharacter(model)
        local name = plr and ((plr.DisplayName ~= plr.Name)
            and (plr.DisplayName .. " (@" .. plr.Name .. ")")
            or plr.Name) or model.Name
        local hum = model:FindFirstChildOfClass("Humanoid")
        local hp = hum and math.floor(hum.Health) or 0
        if ESPConfig.ShowInfo then
            return string.format("[%dm] %s • %d HP", math.floor(dist), name, hp)
        end
        return name
    end

    local isGuard = category == "Guard"
    local display = model:GetAttribute("Display") or model.Name
    local detail = isGuard
        and joinInfo({ model:GetAttribute("GState"), model:GetAttribute("Biome") })
        or joinInfo({ model:GetAttribute("Rarity"), model:GetAttribute("Biome") })
    local tag = isGuard and "GUARD" or "PET"

    if ESPConfig.ShowInfo then
        return string.format("[%dm] %s • %s%s",
            math.floor(dist),
            tag,
            display,
            detail ~= "" and (" • " .. detail) or ""
        )
    end
    return display
end

local RenderConn
RenderConn = RunService.RenderStepped:Connect(function()
    if not BillboardHolder.Parent then
        RenderConn:Disconnect()
        return
    end

    PruneESPCache()

    local myChar = LocalPlayer.Character
    local myRoot = myChar and GetAnchorPart(myChar)
    local origin = myRoot and myRoot.Position or Camera.CFrame.Position

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and ESPConfig.ESPPlayers then
            local char = plr.Character
            local hum = char:FindFirstChildOfClass("Humanoid")
            local anchor = GetAnchorPart(char)

            if anchor and hum and hum.Health > 0 then
                local entry = EnsureBillboard(char, "Player")
                if entry then
                    local dist = (anchor.Position - origin).Magnitude
                    local show = ESPConfig.Enabled and (dist <= ESPConfig.MaxDistance)
                    entry.Gui.Enabled = show
                    if show then
                        ApplyTextSize(entry, ESPConfig.PlayerSize)
                        entry.Label.TextColor3 = ESPConfig.PlayerColor
                        entry.Label.Text = EntityText(char, "Player", dist)
                    end
                end
            end
        end
    end

    for model, category in pairs(TrackedEntities) do
        if model and model.Parent then
            local anchor = GetAnchorPart(model)
            local hum = model:FindFirstChildOfClass("Humanoid")

            if anchor and (not hum or hum.Health > 0) then
                local entry = EnsureBillboard(model, category)
                if entry then
                    local dist = (anchor.Position - origin).Magnitude
                    local catEnabled = (category == "Guard" and ESPConfig.ESPGuards)
                        or (category == "Pet" and ESPConfig.ESPPets)
                    local show = ESPConfig.Enabled and catEnabled and (dist <= ESPConfig.MaxDistance)

                    entry.Gui.Enabled = show
                    if show then
                        local isGuard = (category == "Guard")
                        ApplyTextSize(entry, isGuard and ESPConfig.GuardSize or ESPConfig.PetSize)
                        entry.Label.TextColor3 = isGuard and ESPConfig.GuardColor or ESPConfig.PetColor
                        entry.Label.Text = EntityText(model, category, dist)
                    end
                end
            end
        end
    end
end)

local STOP_KEY = "LoopXCode_ContohESP_Stop"
if type(genv[STOP_KEY]) == "function" then
    pcall(genv[STOP_KEY])
end

local function stopESP()
    if RenderConn then
        pcall(function() RenderConn:Disconnect() end)
        RenderConn = nil
    end
    for model, entry in pairs(ESPCache) do
        if entry.Gui then pcall(function() entry.Gui:Destroy() end) end
        ESPCache[model] = nil
    end
    TrackedEntities = {}
    genv[STOP_KEY] = nil
end

genv[STOP_KEY] = stopESP
if type(STATE) == "table" and type(STATE.onCleanup) == "function" then
    STATE.onCleanup(stopESP)
end

local skipToggle
skipToggle = AddToggle("Skip Tutorial", false, function(v)
    if v then
        SkipTutorial.Run()
        task.delay(0.6, function()
            if skipToggle then
                skipToggle.Set(false, true)
            end
        end)
    end
end)

AddToggle("Pet ESP", false, function(v)
    ESPConfig.ESPPets = v
end)
AddToggle("Guardian ESP", false, function(v)
    ESPConfig.ESPGuards = v
end)
AddToggle("Player ESP", false, function(v)
    ESPConfig.ESPPlayers = v
end)
AddToggle("ESP Info", true, function(v)
    ESPConfig.ShowInfo = v
end)
AddDropdown("ESP Range", { "All", "300 studs", "800 studs", "1500 studs" }, "All", function(v)
    if v == "All" then
        ESPConfig.MaxDistance = math.huge
    else
        ESPConfig.MaxDistance = tonumber(string.match(v, "%d+")) or 1500
    end
end)

-- =====================================================================
-- EXTENDED HACKS — treadmill/claim/upgrade/physics + settings menu
-- =====================================================================
local HardenCfg = {
    SaveHistory = true, SaveUI = true, SaveMenu = true,
    AutoClaimIndex = true, AutoUpgradeTraining = true, AutoTreadmill = true,
    AntiBan = true, GodMode = false, Fly = false, JumpInfinity = false,
    AntiKnockDown = false, Invisible = false, AntiRagdoll = false, AutoAntiSpeed = false,
}
pcall(function() getgenv().LoopXCode_HardenCfg = HardenCfg end)
local HardenHistory = {}
local HardenAlive = function()
    return not STATE or type(STATE.alive) ~= "function" or STATE.alive()
end

local HardenRemote = function(name)
    return RemoteFolder:FindFirstChild(name)
end
local HardenFireRemote = function(name, method)
    local r = HardenRemote(name)
    if r then pcall(function() r[method](r) end) end
end

local HardenSaveSettings = function()
    local ok, s = pcall(function()
        return HttpService:JSONEncode({
            AutoClaimIndex=HardenCfg.AutoClaimIndex, AutoUpgradeTraining=HardenCfg.AutoUpgradeTraining,
            AutoTreadmill=HardenCfg.AutoTreadmill, AntiBan=HardenCfg.AntiBan, GodMode=HardenCfg.GodMode,
            Fly=HardenCfg.Fly, JumpInfinity=HardenCfg.JumpInfinity, AntiKnockDown=HardenCfg.AntiKnockDown,
            Invisible=HardenCfg.Invisible, AntiRagdoll=HardenCfg.AntiRagdoll, AutoAntiSpeed=HardenCfg.AutoAntiSpeed
        })
    end)
    if HardenCfg.SaveHistory and ok and type(s) == "string" then
        HardenHistory[#HardenHistory+1] = string.format("%s %s", os.date("%Y-%m-%d %H:%M:%S"), s)
        if #HardenHistory > 20 then table.remove(HardenHistory, 1) end
        pcall(function() game:GetService("ReplicatedStorage"):SetAttribute("LoopXCodeExtendedCfg", s) end)
    end
end
pcall(function() getgenv().LoopXCode_HardenSave = HardenSaveSettings end)

local HardenClaimIndex = function()
    if LocalPlayer and HardenCfg.AutoClaimIndex then
        pcall(function() LocalPlayer:SetAttribute("OfflineBoosted", true) end)
        for _, name in ipairs({"ClaimIndex", "FreeReward", "OfflineBoosted", "OfflineEarnings"}) do
            HardenFireRemote(name, "InvokeServer")
        end
    end
end

local HardenTreadmillTick = function()
    HardenFireRemote("TrainTap", "FireServer")
end

local HardenUpgradeTraining = function()
    if not HardenCfg.AutoUpgradeTraining or not LocalPlayer then return end
    local bases = Workspace:FindFirstChild("PetsGame") and Workspace.PetsGame:FindFirstChild("Bases")
    if bases then
        for _, base in ipairs(bases:GetChildren()) do
            for _, child in ipairs(base:GetChildren()) do
                if child:IsA("Model") then
                    local upgradeSign = child:FindFirstChild("UpgradeSign")
                    if upgradeSign then
                        local detector = upgradeSign:FindFirstChild("ClickDetector") or upgradeSign:FindFirstChild("Remote")
                        pcall(function()
                            if detector and detector.Name:find("ClickDetector", 1, true) then
                                fireclickdetector(detector)
                            else
                                HardenFireRemote("UpgradeDummy", "FireServer")
                            end
                        end)
                    end
                end
            end
        end
    end
end

local HardenAutoClaimLoop = function()
    while HardenAlive() do
        HardenClaimIndex()
        HardenTreadmillTick()
        HardenUpgradeTraining()
        task.wait(0.5)
    end
end
task.spawn(HardenAutoClaimLoop)

local HardenPhysicsMain = function()
    while HardenAlive() do
        task.wait(0.20)
        if HardenCfg.AntiSpeed then
            for _, player in ipairs(Players:GetPlayers()) do
                local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
                if hum and player.Character then hum.WalkSpeed = math.huge end
            end
        end
        if HardenCfg.GodMode then
            for _, player in ipairs(Players:GetPlayers()) do
                local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
                if hum then
                    hum.MaxHealth = math.huge
                    hum.Health = 999999
                end
            end
        end
        if HardenCfg.Fly and LocalPlayer and LocalPlayer.Character then
            local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.AutoRotate = false
                hum.JumpPower = 100
                if workspace.Gravity > 0 then
                    local okv, v = pcall(function() return hum.AssemblyLinearVelocity end)
                    if okv and typeof(v) == "Vector3" and v.Y < 12 then
                        hum.AssemblyLinearVelocity = Vector3.new(v.X, v.Y + 8, v.Z)
                    end
                end
            end
        end
        if HardenCfg.JumpInfinity and LocalPlayer and LocalPlayer.Character then
            local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum then
                hum.JumpPower = 9999
                pcall(function() hum.JumpHeight = 30 end)
            end
        end
        if HardenCfg.Invisible and LocalPlayer and LocalPlayer.Character then
            local char = LocalPlayer.Character
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then part.Transparency = 1 end
            end
        end
        if HardenCfg.AntiKnockDown then
            for _, player in ipairs(Players:GetPlayers()) do
                local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
                if hum then
                    hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
                end
            end
        end
        if HardenCfg.AntiRagdoll then
            for _, player in ipairs(Players:GetPlayers()) do
                local char = player.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if char and hum then
                    for _, part in ipairs(char:GetDescendants()) do
                        if part:IsA("BasePart") then part.Anchored = true end
                    end
                    hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
                end
            end
        end
        if HardenCfg.AntiBan and LocalPlayer then
            pcall(function() LocalPlayer:SetAttribute("OfflineBoosted", true) end)
        end
        HardenSaveSettings()
        if not HardenCfg.AntiRagdoll and not HardenCfg.Invisible then
            for _, player in ipairs(Players:GetPlayers()) do
                local char = player.Character
                if char then
                    for _, part in ipairs(char:GetDescendants()) do
                        if part:IsA("BasePart") then part.Anchored = false end
                    end
                end
            end
        end
    end
end
task.spawn(HardenPhysicsMain)

-- Reset physical state left by previous toggles/rejoins.
task.delay(0.5, function()
    local char = LocalPlayer and LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    pcall(function()
        if hum then
            hum.MaxHealth = 100
            hum.Health = 100
            hum.JumpPower = 50
            hum.JumpHeight = 7.2
            hum.WalkSpeed = 26
        end
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then part.Transparency = 0 end
            end
        end
    end)
end)

local HardenFeatureSection
local HardenFeatureToggle

local HardenFeatureCfg = {
    AutoClaimIndex=true, AutoUpgradeTraining=true, AutoTreadmill=true, AntiBan=true,
    GodMode=true, Fly=true, JumpInfinity=true, AntiKnockDown=true, Invisible=true,
    AntiRagdoll=true, AutoAntiSpeed=true
}
local HardenFeatureKeys = {"AutoClaimIndex","AutoUpgradeTraining","AutoTreadmill","AntiBan","GodMode","Fly","JumpInfinity","AntiKnockDown","Invisible","AntiRagdoll","AutoAntiSpeed"}
local HardenFeatureLabels = {
    AutoClaimIndex="Auto Claim Index", AutoUpgradeTraining="Upgrade Kandang", AutoTreadmill="Auto Treadmill",
    AntiBan="Anti Ban", GodMode="God Mode", Fly="Fly", JumpInfinity="Jump Infinity",
    AntiKnockDown="Anti Knock Down", Invisible="Invisible", AntiRagdoll="Anti Ragdoll", AutoAntiSpeed="Auto Anti Speed"
}
local HardenFeatureDescs = {
    AutoClaimIndex="Claims every claim index and free reward", AutoUpgradeTraining="Clicks every TrainingStation upgrade sign", AutoTreadmill="Clicks TrainTap continuously",
    AntiBan="Spoofs OfflineBoosted and toggles normal offline state", GodMode="Sets infinite health on all players", Fly="Helper for air jump/fly",
    JumpInfinity="Changes state to jumping on loop", AntiKnockDown="Disables FallingDown and FreeFall", Invisible="Makes local character invisible",
    AntiRagdoll="Anchors characters and disables ragdoll states", AutoAntiSpeed="Sets WalkSpeed to infinite for everyone"
}

-- Restore physical state when a toggle is switched off
local HardenRestore = {}
local HardenCaptureStats = function(key)
    local char = LocalPlayer and LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local parts = {}
    if char then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then parts[part] = part.Transparency end
        end
    end
    return {
        jump = hum and hum.JumpPower, height = hum and hum.JumpHeight,
        walk = hum and hum.WalkSpeed, max = hum and hum.MaxHealth,
        health = hum and hum.Health, parts = parts
    }
end
local HardenRestoreStats = function(key, stats)
    if not stats then return end
    local char = LocalPlayer and LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    pcall(function()
        if hum then
            if stats.jump then hum.JumpPower = stats.jump end
            if stats.height then hum.JumpHeight = stats.height end
            if stats.walk then hum.WalkSpeed = stats.walk end
            if stats.max then hum.MaxHealth = stats.max end
            if stats.health then hum.Health = stats.health end
        end
    end)
    if key == "Invisible" and char then
        for part, transparency in pairs(stats.parts or {}) do
            if part.Parent then part.Transparency = transparency end
        end
    end
    if key == "AntiBan" and LocalPlayer then
        pcall(function() LocalPlayer:SetAttribute("OfflineBoosted", false) end)
    end
end

pcall(function()
    getgenv().LoopXCode_HardenToggle = function(key, v)
        if HardenCfg[key] == nil then return end
        if v and not HardenRestore[key] then HardenRestore[key] = HardenCaptureStats(key) end
        HardenCfg[key] = v
        if not v then HardenRestoreStats(key, HardenRestore[key]) end
        pcall(function() HardenSaveSettings() end)
    end
end)

-- WindUI settings for hardened hacks
if not USE_EXTERNAL_UI and AutoStealWindUIWindow then
    local HardenTab = AutoStealWindUIWindow:Tab({ Title = "Settings", Icon = "settings-2" })
    HardenFeatureSection = HardenTab:Section({ Title = "Features", Opened = true })
    HardenFeatureToggle = function(title, desc, key, default)
        local t = HardenFeatureSection:Toggle({
            Title = title, Desc = desc, Value = HardenCfg[key] ~= false,
            Callback = function(v)
                if v and not HardenRestore[key] then HardenRestore[key] = HardenCaptureStats(key) end
                HardenCfg[key] = v
                if not v then HardenRestoreStats(key, HardenRestore[key]) end
                HardenSaveSettings()
            end
        })
        pcall(function()
            local f = t and t.ElementFrame
            if f then
                f.Size = UDim2.new(1, 0, 0, 0)
                f.Position = UDim2.new(0.5, 0, 0.5, 0)
                f.AnchorPoint = Vector2.new(0.5, 0.5)
            end
        end)
    end
    for _, key in ipairs(HardenFeatureKeys) do
        HardenFeatureToggle(HardenFeatureLabels[key], HardenFeatureDescs[key], key, true)
    end
    HardenTab:Section({ Title = "Save History", Opened = true })
    HardenTab:Toggle({
        Title = "Save History",
        Desc = "Writes settings to LocalStorage",
        Value = HardenCfg.SaveHistory ~= false,
        Callback = function(v) HardenCfg.SaveHistory = v end
    })
    HardenTab:Section({ Title = "Save UI", Opened = true })
    HardenTab:Toggle({
        Title = "Save UI",
        Desc = "Keeps WindUI window state",
        Value = true,
        Callback = function(v) HardenCfg.SaveUI = v end
    })
    HardenTab:Section({ Title = "Save Menu", Opened = true })
    HardenTab:Toggle({
        Title = "Save Menu",
        Desc = "Saves extended menu state",
        Value = true,
        Callback = function(v) HardenCfg.SaveMenu = v end
    })
    HardenTab:Button({
        Title = "Export Config",
        Desc = "Copies settings JSON",
        Callback = function() HardenSaveSettings(); setclipboard(HttpService:JSONEncode(HardenCfg)) end
    })
end

-- Floating open button: visible only while the WindUI window is minimized/closed.
if not USE_EXTERNAL_UI and AutoStealWindUIWindow and ParentGui then
    local FloatGui = Instance.new("ScreenGui")
    FloatGui.Name = "LoopXCode_FloatingToggle"
    FloatGui.ResetOnSpawn = false
    FloatGui.DisplayOrder = 50
    FloatGui.Parent = ParentGui

    local FloatBtn = Instance.new("TextButton")
    FloatBtn.Name = "OpenAutoSteal"
    FloatBtn.Size = UDim2.new(0, 132, 0, 34)
    FloatBtn.Position = UDim2.new(0, 18, 1, -52)
    FloatBtn.BackgroundColor3 = Color3.fromRGB(17, 17, 22)
    FloatBtn.Text = "AUTO STEAL"
    FloatBtn.Font = Enum.Font.FredokaOne
    FloatBtn.TextSize = 13
    FloatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    FloatBtn.Parent = FloatGui
    Instance.new("UICorner", FloatBtn).CornerRadius = UDim.new(0, 6)
    AddStroke(FloatBtn, 1.4, Color3.fromRGB(90, 90, 110), 0)
    AddTextStroke(FloatBtn, 1.2)

    local openFloatWindow = function()
        pcall(function()
            if AutoStealWindUIWindow.Closed then
                AutoStealWindUIWindow:Open()
            else
                AutoStealWindUIWindow:Toggle()
            end
        end)
    end
    MakeDraggable(FloatBtn, FloatBtn, openFloatWindow)
    FloatBtn.MouseButton1Click:Connect(openFloatWindow)

    task.spawn(function()
        while FloatGui.Parent and HardenAlive() do
            local closed = false
            pcall(function() closed = AutoStealWindUIWindow.Closed == true end)
            FloatGui.Enabled = closed
            task.wait(0.2)
        end
    end)

    if type(STATE) == "table" and type(STATE.onCleanup) == "function" then
        STATE.onCleanup(function() pcall(function() FloatGui:Destroy() end) end)
    end
end

-- Stale-screen cleanup is done once, synchronously, at the start of section 6.
-- (No repeating loop: hiding every-second risked blanking the live UI's own
--  WindUI/Notifications, Dropdowns and Tooltips infrastructure screens.)

-- =====================================================================
-- 6. EXTERNAL UI — created in THIS same run so one execute shows everything.
--    Engine above set all getgenv handles; no readfile / waitHandle needed.
-- =====================================================================
do
    -- Destroy every stale WindUI screen BEFORE loading the library, otherwise
    -- WindUI's save-state rebinds to an old ScreenGui and CreateWindow errors.
    for _, o in ipairs(ParentGui:GetChildren()) do
        local n = tostring(o.Name or "")
        if o:IsA("ScreenGui") and (n == "WindUI" or n:lower():find("windui/", 1, true)) then
            pcall(function() o:Destroy() end)
        end
    end
    local okLib, libOrErr = pcall(function()
        return loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
    end)
    if okLib and type(libOrErr) == "table" and type(libOrErr.CreateWindow) == "function" then
        local UIWindow = libOrErr:CreateWindow({
            Title = "LoopXCode", Icon = "crosshair", Author = "LoopXCode",
            Folder = "LoopXCode_Defaults_v2", -- fresh folder: no stale saved-state from earlier runs
            Size = UDim2.fromOffset(560, 610), MinSize = Vector2.new(540, 480),
            MaxSize = Vector2.new(700, 760), ToggleKey = Enum.KeyCode.RightShift,
            Transparent = true, Theme = "Dark", Resizable = true,
            SideBarWidth = 170, HideSearchBar = true, ScrollBarEnabled = false
        })
        pcall(function() UIWindow.Visible = true UIWindow.Closed = false if type(UIWindow.Open)=="function" then UIWindow:Open() end end)
        pcall(function() getgenv().LoopXCode_UIWindow = UIWindow end)

        -- Capture this run's WindUI screen so live-reload can tear it down cleanly.
        local uiScreen = nil
        pcall(function()
            if type(UIWindow.GetScreenGui)=="function" then uiScreen = UIWindow:GetScreenGui() end
        end)
        if type(STATE)=="table" and type(STATE.onCleanup)=="function" then
            STATE.onCleanup(function()
                pcall(function() if uiScreen then uiScreen:Destroy() end end)
                pcall(function() getgenv().LoopXCode_UIWindow = nil end)
            end)
        end

        local g = getgenv()
        local S = g.LoopXCode_StealCfg or StealCfg
        local A = g.LoopXCode_ApplyAutoSteal or applyAutoSteal
        local E = g.LoopXCode_EquipBestSpeed or equipBestSpeed
        local HC = g.LoopXCode_HardenCfg or HardenCfg
        local HT = g.LoopXCode_HardenToggle
        local HS = g.LoopXCode_HardenSave
        local EC = g.LoopXCode_ESPConfig or ESPConfig
        local ST = g.LoopXCode_SkipTutorial or SkipTutorial

        local Tab = UIWindow:Tab({ Title = "Controls", Icon = "sliders-horizontal" })
        local TargetSection = Tab:Section({ Title = "Target", Opened = true })
        local TargetParagraph = TargetSection:Paragraph({ Title = "Current Target", Desc = "Target: none" })
        local function setTargetText(info)
            if not info then pcall(function() TargetParagraph:SetDesc("Target: none") end) return end
            local pet = tostring(info.name or "?")
            if info.display and info.display ~= "" and info.display ~= info.name then
                pet = string.format("%s (%s)", tostring(info.display), pet)
            end
            pcall(function() TargetParagraph:SetDesc(string.format(
                "Map: %s\nTier: %s\nEgg: %s",
                tostring(info.map or "?"), tostring(info.tier or info.rarity or "?"), pet)) end)
        end
        pcall(function() g.LoopXCode_SetTargetText = setTargetText end)
        -- Route engine's existing updateStealInfo into the new paragraph too.
        updateStealInfo = setTargetText

        local CaptureSection = Tab:Section({ Title = "Capture", Opened = true })
        CaptureSection:Toggle({ Title = "Auto Steal", Desc = "Travel, lasso, reel, instant safe-zone escape",
            Value = S.Enabled == true,
            Callback = function(v) if type(A)=="function" then A(v) else S.Enabled=v end end })
        CaptureSection:Dropdown({ Title = "Steal Map", Values = MAP_LIST,
            Value = S.TargetMap or "All", Callback = function(v) S.TargetMap=v end })
        CaptureSection:Dropdown({ Title = "Steal Filter", Values = { "All", "Rarity", "Min Weight", "Value", "Name" },
            Value = S.FilterMode or "All", Callback = function(v) S.FilterMode=v end })
        CaptureSection:Dropdown({ Title = "Steal Priority", Values = { "Highest Value", "Rare First", "Closest Egg" },
            Value = S.Priority or "Highest Tier", Callback = function(v) S.Priority=v end })
        CaptureSection:Dropdown({ Title = "Steal Reel", Values = { "Safe", "Fast" },
            Value = S.ReelMode or "Fast", Callback = function(v) S.ReelMode=v end })
        CaptureSection:Dropdown({ Title = "Steal Rarity", Values = TIER_LIST,
            Value = S.EggTier or "Any", Callback = function(v) S.EggTier=v S.Rarity=v end })
        CaptureSection:Dropdown({ Title = "Steal Value", Values = VALUE_TIERS,
            Value = S.ValueTier or "1k", Callback = function(v) S.ValueTier=v S.MinValue=VALUE_MULT[v] or 1e3 end })
        CaptureSection:Input({ Title = "Steal Min Weight", Value = tostring(S.MinWeight or 1), Placeholder = "Example: 5",
            Callback = function(v) local n=tonumber(v) if n then S.MinWeight=n end end })
        CaptureSection:Input({ Title = "Steal By Name", Value = tostring(S.CustomPet or ""), Placeholder = "Egg type (e.g. MoonlitEgg)",
            Callback = function(v) S.CustomPet=tostring(v or "") end })
        CaptureSection:Input({ Title = "Escape At", Value = tostring(S.TeleportAt or 0.99), Placeholder = "0.99",
            Callback = function(v) local n=tonumber(v) if n then S.TeleportAt=math.clamp(n,0.5,0.99) end end })
        CaptureSection:Toggle({ Title = "Instant Safe TP", Desc = "Teleport before guard hit when pull is weak",
            Value = S.InstantTP ~= false, Callback = function(v) S.InstantTP=v end })
        CaptureSection:Toggle({ Title = "TP On Guard Hit", Desc = "Emergency escape if GuardHit rises",
            Value = S.TPOnGuardHit ~= false, Callback = function(v) S.TPOnGuardHit=v end })
        CaptureSection:Toggle({ Title = "Auto Equip Best Speed", Desc = "Equip owned pet with highest Speed",
            Value = false, Callback = function(v) if v and type(E)=="function" then task.spawn(E) end end })

        local SettingsTab = UIWindow:Tab({ Title = "Settings", Icon = "settings-2" })
        local FeatureSection = SettingsTab:Section({ Title = "Features", Opened = true })
        local featureList = {
            { "Auto Claim Index","AutoClaimIndex" }, { "Upgrade Kandang","AutoUpgradeTraining" },
            { "Auto Treadmill","AutoTreadmill" }, { "Anti Ban","AntiBan" }, { "God Mode","GodMode" },
            { "Fly","Fly" }, { "Jump Infinity","JumpInfinity" }, { "Anti Knock Down","AntiKnockDown" },
            { "Invisible","Invisible" }, { "Anti Ragdoll","AntiRagdoll" }, { "Auto Anti Speed","AutoAntiSpeed" }
        }
        for _, item in ipairs(featureList) do
            FeatureSection:Toggle({ Title = item[1], Desc = "Toggle " .. item[1],
                Value = HC and HC[item[2]] ~= false,
                Callback = function(v)
                    if type(HT)=="function" then HT(item[2], v) elseif HC then HC[item[2]]=v end
                end })
        end
        local ESPSection = SettingsTab:Section({ Title = "ESP", Opened = true })
        ESPSection:Toggle({ Title="Pet ESP", Value=EC and EC.ESPPets==true, Callback=function(v) if EC then EC.ESPPets=v end end })
        ESPSection:Toggle({ Title="Guardian ESP", Value=EC and EC.ESPGuards==true, Callback=function(v) if EC then EC.ESPGuards=v end end })
        ESPSection:Toggle({ Title="Player ESP", Value=EC and EC.ESPPlayers==true, Callback=function(v) if EC then EC.ESPPlayers=v end end })
        ESPSection:Toggle({ Title="ESP Info", Value=not EC or EC.ShowInfo~=false, Callback=function(v) if EC then EC.ShowInfo=v end end })
        ESPSection:Dropdown({ Title="ESP Range", Values={"All","300 studs","800 studs","1500 studs"}, Value="All",
            Callback=function(v) if not EC then return end if v=="All" then EC.MaxDistance=math.huge else EC.MaxDistance=tonumber(string.match(v,"%d+")) or 1500 end end })
        local MiscSection = SettingsTab:Section({ Title = "Misc", Opened = true })
        MiscSection:Button({ Title="Skip Tutorial", Desc="Fires the same tutorial skip remote",
            Callback=function() if ST and type(ST.Run)=="function" then task.spawn(ST.Run) end end })
        MiscSection:Button({ Title="Export Config", Desc="Copies settings JSON", Callback=function()
            if type(HS)=="function" then pcall(HS) end
            local ok,enc=pcall(function() return HttpService:JSONEncode({StealCfg=S,HardenCfg=HC,ESPConfig=EC}) end)
            if ok then pcall(function() setclipboard(enc) end) end
        end })

        -- Floating open button on the left edge; appears while minimized.
        for _,o in ipairs(ParentGui:GetChildren()) do
            if o.Name=="LoopXCode_FloatingToggle" then pcall(function() o:Destroy() end) end
        end
        local FloatGui = Instance.new("ScreenGui")
        FloatGui.Name="LoopXCode_FloatingToggle" FloatGui.ResetOnSpawn=false FloatGui.DisplayOrder=50 FloatGui.Parent=ParentGui
        local FloatBtn=Instance.new("TextButton")
        FloatBtn.Name="OpenLoopXCode" FloatBtn.Size=UDim2.new(0,128,0,38) FloatBtn.Position=UDim2.new(0,16,0.5,-19)
        FloatBtn.BackgroundColor3=Color3.fromRGB(17,17,22) FloatBtn.Text="◉ LOOPXCODE" FloatBtn.Font=Enum.Font.FredokaOne
        FloatBtn.TextSize=12 FloatBtn.TextColor3=Color3.fromRGB(255,255,255) FloatBtn.Parent=FloatGui
        Instance.new("UICorner",FloatBtn).CornerRadius=UDim.new(1,0)
        local strk=Instance.new("UIStroke") strk.Thickness=1.4 strk.Color=Color3.fromRGB(90,90,110) strk.Parent=FloatBtn
        local function openWindow() pcall(function() if UIWindow.Closed then UIWindow:Open() end end) end
        FloatBtn.Activated:Connect(openWindow) FloatBtn.MouseButton1Click:Connect(openWindow) FloatBtn.TouchTap:Connect(openWindow)
        local dragging,dragStart,startPos=false,nil,nil
        FloatBtn.InputBegan:Connect(function(input)
            if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
                dragging=true dragStart=input.Position startPos=FloatBtn.Position end end)
        UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then
                local delta=input.Position-dragStart
                FloatBtn.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+delta.X,startPos.Y.Scale,startPos.Y.Offset+delta.Y) end end)
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=false end end)
        task.spawn(function() while FloatGui.Parent do local closed=false pcall(function() closed=UIWindow.Closed==true end) FloatGui.Enabled=closed task.wait(0.2) end end)
        if type(STATE)=="table" and type(STATE.onCleanup)=="function" then
            STATE.onCleanup(function() pcall(function() FloatGui:Destroy() end) end)
        end
    end
end
