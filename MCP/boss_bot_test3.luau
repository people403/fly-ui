local H=getgenv().ElenaHub
local p=game.Players.LocalPlayer
local out={}
local function pos()
  local hrp=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
  return hrp and tostring(hrp.Position) or 'none'
end
out.before=pos()
H.setBossBotMap(1)
H.setBossBot(true)
out.started=H.bossBotStats()
local t0=os.clock()
while os.clock()-t0<18 and not (p:GetAttribute('ZoneBossActive') or p:GetAttribute('TowerActive')) do task.wait(0.2) end
out.entered=not not (p:GetAttribute('ZoneBossActive') or p:GetAttribute('TowerActive'))
out.entryPos=pos()
out.entryStats=H.bossBotStats()
task.wait(5)
out.afterFlyPos=pos()
out.afterFly=H.bossBotStats()
return out
