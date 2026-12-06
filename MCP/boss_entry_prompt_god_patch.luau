local LP = game.Players.LocalPlayer
local H = getgenv().ElenaHub
local panel = LP:FindFirstChildOfClass('PlayerGui')
local inv = panel and panel:FindFirstChild('SlashInventory')
local equip = inv and inv:FindFirstChild('EquipRequest')
if equip then equip:Fire('f99eb875-0569-40c8-bce7-dea0ba61dd54') end
task.wait(0.4)

local portal = game.Workspace:FindFirstChild('GalacticBossPortal')
local entrance = portal and portal:FindFirstChild('Entrance')
local prompt = entrance and entrance:FindFirstChild('JoinGalacticBoss')
if not prompt then return { ok = false, why = 'no entrance prompt' } end

local hrp = LP.Character:FindFirstChild('HumanoidRootPart')
LP:SetAttribute('SlashCarrying', 'god_entry_test')
local okGlide = H.debug.glideTo(-2028, 9, 64.5)
LP:SetAttribute('SlashCarrying', nil)
job.log('glide=' .. tostring(okGlide) .. ' before=' .. tostring(hrp.Position))
task.wait(0.7)
fireproximityprompt(prompt)
job.log('prompt fired')
local t0 = os.clock()
while os.clock() - t0 < 12 and not LP:GetAttribute('ZoneBossActive') do
  task.wait(0.2)
end
task.wait(0.6)
local hum = LP.Character:FindFirstChildOfClass('Humanoid')
return { ok = true, glide = okGlide, active = LP:GetAttribute('ZoneBossActive'), zone = H.zone(), pos = tostring(hrp.Position), health = hum.Health, max = hum.MaxHealth, god = H.godStats() }
