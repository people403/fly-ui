local LP = game.Players.LocalPlayer
local H = getgenv().ElenaHub
local panel = LP:FindFirstChildOfClass('PlayerGui')
local inv = panel and panel:FindFirstChild('SlashInventory')
local equip = inv and inv:FindFirstChild('EquipRequest')
if equip then equip:Fire('f99eb875-0569-40c8-bce7-dea0ba61dd54') end
task.wait(0.5)

local portal = game.Workspace:FindFirstChild('GalacticBossPortal')
local prompt = portal and portal:FindFirstChild('JoinGalacticBoss', true)
if not prompt then return { ok = false, why = 'no prompt' } end

local hrp = LP.Character:FindFirstChild('HumanoidRootPart')
hrp.CFrame = CFrame.new(-2028, 9, 64.5)
hrp.AssemblyLinearVelocity = Vector3.zero
task.wait(0.3)
job.log('before fire pos=' .. tostring(hrp.Position) .. ' active=' .. tostring(LP:GetAttribute('ZoneBossActive')))

local okFire = pcall(function() fireproximityprompt(prompt, 0.5, true) end)
job.log('fire ok=' .. tostring(okFire))
local t0 = os.clock()
while os.clock() - t0 < 14 and not LP:GetAttribute('ZoneBossActive') do
  hrp.CFrame = CFrame.new(-2028, 9, 64.5)
  hrp.AssemblyLinearVelocity = Vector3.zero
  task.wait(0.1)
end
task.wait(0.8)
local hum = LP.Character:FindFirstChildOfClass('Humanoid')
return { ok = okFire, active = LP:GetAttribute('ZoneBossActive'), zone = H.zone(), pos = tostring(hrp.Position), health = hum.Health, god = H.godStats() }
