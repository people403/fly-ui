--[[
    ====================================================================
    LXC FLOATING TOGGLE BUTTON (STANDALONE ROBLOX LUAU)
    - Kotak Dark Mode (#0e0e12) dengan sudut membulat (14px)
    - Tulisan tebal "LXC" + indikator garis bawah (accent pill)
    - Bisa digeser bebas (PC & Mobile) & diklik untuk Toggle UI Utama
    ====================================================================
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- Safe GUI Parent (Executor gethui / CoreGui / PlayerGui)
local function GetGuiParent()
    local ok, res = pcall(function()
        return gethui and gethui() or CoreGui
    end)
    if ok and res then return res end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local ParentGui = GetGuiParent()
if ParentGui:FindFirstChild("LXC_ToggleGui") then
    ParentGui.LXC_ToggleGui:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "LXC_ToggleGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = ParentGui

-- Konfigurasi Ukuran & Warna Aksen
local BOX_SIZE = 56
local ACCENT_COLOR = Color3.fromRGB(255, 255, 255)

-- Kotak Tombol Toggle "LXC"
local LXCButton = Instance.new("TextButton")
LXCButton.Name = "LXC_FloatingToggle"
LXCButton.Size = UDim2.new(0, BOX_SIZE, 0, BOX_SIZE)
LXCButton.Position = UDim2.new(0, 24, 0.5, -math.floor(BOX_SIZE / 2))
LXCButton.BackgroundColor3 = Color3.fromRGB(14, 14, 18) -- #0e0e12
LXCButton.AutoButtonColor = false
LXCButton.Text = ""
LXCButton.Parent = ScreenGui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 14)
Corner.Parent = LXCButton

local Stroke = Instance.new("UIStroke")
Stroke.Thickness = 1.5
Stroke.Color = Color3.fromRGB(58, 58, 68) -- #3a3a44
Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
Stroke.Parent = LXCButton

-- Teks "LXC"
local Label = Instance.new("TextLabel")
Label.Size = UDim2.new(1, 0, 0, 22)
Label.Position = UDim2.new(0, 0, 0.5, -13)
Label.BackgroundTransparency = 1
Label.Font = Enum.Font.FredokaOne
Label.TextSize = 15
Label.TextColor3 = Color3.fromRGB(255, 255, 255)
Label.Text = "LXC"
Label.Parent = LXCButton

local TextOutline = Instance.new("UIStroke")
TextOutline.Thickness = 1.2
TextOutline.Color = Color3.fromRGB(0, 0, 0)
TextOutline.Parent = Label

-- Indikator Garis Bawah (Bottom Pill Accent)
local AccentPill = Instance.new("Frame")
AccentPill.Size = UDim2.new(0, 20, 0, 3)
AccentPill.Position = UDim2.new(0.5, -10, 0.5, 11)
AccentPill.BackgroundColor3 = Color3.fromRGB(82, 82, 91)
AccentPill.BorderSizePixel = 0
AccentPill.Parent = LXCButton
Instance.new("UICorner", AccentPill).CornerRadius = UDim.new(1, 0)

-- =====================================================================
-- LOGIKA TOGGLE & DRAG (ANTI BENTROK ANTARA GESER DAN KLIK)
-- =====================================================================
local isToggled = false
local dragging = false
local dragStart, startPos
local movedDist = 0

local function OnToggleChanged(state)
    -- Efek visual aktif / nonaktif pada tombol LXC
    TweenService:Create(Stroke, TweenInfo.new(0.16), {
        Color = state and ACCENT_COLOR or Color3.fromRGB(58, 58, 68)
    }):Play()
    TweenService:Create(AccentPill, TweenInfo.new(0.16), {
        BackgroundColor3 = state and ACCENT_COLOR or Color3.fromRGB(82, 82, 91)
    }):Play()

    -- Hubungkan ke UI utama kamu di sini:
    -- Contoh: MainFrame.Visible = not state
    print("LXC Toggle:", state and "ON" or "OFF")
end

LXCButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        movedDist = 0
        dragStart = input.Position
        startPos = LXCButton.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        movedDist = delta.Magnitude
        LXCButton.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if dragging then
            dragging = false
            -- Jika tidak digeser (jarak <= 5px), jalankan aksi klik Toggle
            if movedDist <= 5 then
                isToggled = not isToggled
                OnToggleChanged(isToggled)
            end
        end
    end
end)