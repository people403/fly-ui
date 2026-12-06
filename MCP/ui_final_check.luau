local H = getgenv().ElenaHub
local UIS = game:GetService('UserInputService')
local tabMain = H.setTab('Main')
local tabBad = H.setTab('utama')
local gp = game.Players.LocalPlayer:FindFirstChildOfClass('PlayerGui')
local screens = {}
if gp then
  for _, s in ipairs(gp:GetChildren()) do
    local n = s.Name:lower()
    if n:find('elena') or n:find('hub') or n:find('mini') then
      table.insert(screens, { name = s.Name, enabled = s.Enabled, class = s.ClassName })
    end
  end
end
return { tabMain = tabMain, tabBad = tabBad, mouseEnabled = UIS.MouseEnabled, cursorIcon = tostring(UIS:GetMouseIcon()), screens = screens, god = H.godStats(), run = H.runId }
