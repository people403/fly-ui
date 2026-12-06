local LP = game.Players.LocalPlayer
local H = getgenv().ElenaHub
local panel = LP:FindFirstChildOfClass('PlayerGui')
local inv = panel and panel:FindFirstChild('SlashInventory')
local equip = inv and inv:FindFirstChild('EquipRequest')
if equip then equip:Fire('f99eb875-0569-40c8-bce7-dea0ba61dd54') end
task.wait(0.7)
local rs = game:GetService('ReplicatedStorage')
local req = rs:FindFirstChild('SlashGameplay') and rs.SlashGameplay:FindFirstChild('ZoneBossRequest')
if not req then return { ok = false, why = 'no ZoneBossRequest' } end
local ok, res = pcall(function() return req:InvokeServer('Join') end)
task.wait(1.0)
local hum = LP.Character:FindFirstChildOfClass('Humanoid')
local hrp = LP.Character:FindFirstChild('HumanoidRootPart')
return { ok = ok, res = tostring(res), active = LP:GetAttribute('ZoneBossActive'), zone = H.zone(), pos = tostring(hrp.Position), health = hum.Health, god = H.godStats() }
