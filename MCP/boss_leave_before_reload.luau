local LP = game.Players.LocalPlayer
local rs = game:GetService('ReplicatedStorage')
local req = rs:FindFirstChild('SlashGameplay') and rs.SlashGameplay:FindFirstChild('ZoneBossRequest')
if not req then return { ok = false, why = 'no request' } end
local ok, res = pcall(function() return req:InvokeServer('Leave') end)
task.wait(1.2)
local hrp = LP.Character:FindFirstChild('HumanoidRootPart')
return { ok = ok, res = tostring(res), active = LP:GetAttribute('ZoneBossActive'), pos = tostring(hrp.Position), health = LP.Character:FindFirstChildOfClass('Humanoid').Health }
