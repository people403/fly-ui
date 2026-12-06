local H = getgenv().ElenaHub
local LP = game.Players.LocalPlayer
local char = LP.Character
local hum = char:FindFirstChildOfClass('Humanoid')
local hrp = char:FindFirstChild('HumanoidRootPart')

H.setGod('god', false)
task.wait(0.2)
LP:SetAttribute('SlashPvPKnockbackUntil', 9999999999)
char:SetAttribute('Ragdolled', true)
hrp.AssemblyLinearVelocity = Vector3.new(120, 70, 120)
local mid = { god = H.godStats().god, knock = H.godStats().knockback, pvp = LP:GetAttribute('SlashPvPKnockbackUntil'), rag = char:GetAttribute('Ragdolled'), v = tostring(hrp.AssemblyLinearVelocity) }

task.wait(0.4)
local after = { pvp = LP:GetAttribute('SlashPvPKnockbackUntil'), rag = char:GetAttribute('Ragdolled'), state = tostring(hum:GetState()), v = tostring(hrp.AssemblyLinearVelocity), stats = H.godStats() }

H.setGod('god', true)
task.wait(0.2)
local final = { health = hum.Health, max = hum.MaxHealth, god = H.godStats().god }
return { mid = mid, after = after, final = final }
