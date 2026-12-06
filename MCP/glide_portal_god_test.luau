local LP = game.Players.LocalPlayer
local H = getgenv().ElenaHub
local hrp = LP.Character:FindFirstChild('HumanoidRootPart')
LP:SetAttribute('SlashCarrying', 'god_test_glide')
local ok = H.debug.glideTo(-2028, 21.55, 71.38)
LP:SetAttribute('SlashCarrying', nil)
task.wait(0.3)
return { ok = ok, pos = tostring(hrp.Position), health = LP.Character:FindFirstChildOfClass('Humanoid').Health }
