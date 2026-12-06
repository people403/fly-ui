local H = getgenv().ElenaHub
local UIS = game:GetService('UserInputService')
local LP = game.Players.LocalPlayer
local tabMain = H.setTab('Main')
local tabBad = H.setTab('utama')
local screens = {}
local gp = LP:FindFirstChildOfClass('PlayerGui')
if gp then
  for _, s in ipairs(gp:GetChildren()) do
    local n = s.Name:lower()
    if n:find('elena') or n:find('hub') or n:find('mini') then
      table.insert(screens, { name = s.Name, enabled = s.Enabled, class = s.ClassName })
    end
  end
end
local icon = '?'
pcall(function() icon = tostring(LP:GetMouse().Icon) end)
return { tabMain = tabMain, tabBad = tabBad, mouseEnabled = UIS.MouseEnabled, cursorIcon = icon, screens = screens, god = H.godStats(), run = H.runId }
