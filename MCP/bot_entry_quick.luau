local H=getgenv().ElenaHub
local p=game.Players.LocalPlayer
H.setBossBot(false)
H.setBossBotMap(1)
H.setBossBot(true)
local t0=os.clock()
while os.clock()-t0<14 and not p:GetAttribute('ZoneBossActive') do task.wait(0.2) end
task.wait(3)
local h=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
return {zone=not not p:GetAttribute('ZoneBossActive'), pos=h and tostring(h.Position) or 'none', bot=H.bossBotStats()}
