local H=getgenv().ElenaHub
local p=game.Players.LocalPlayer
H.setSuperSpeed(0.35)
H.setSuperAttack(false)
H.setBossBot(false)
H.setBossBotMap(2)
H.setBossBot(true)
local out={}
for i=1,15 do
  local h=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
  out[i]={t=i,zone=not not p:GetAttribute('ZoneBossActive'),pos=h and tostring(h.Position) or 'none',bot=H.bossBotStats()}
  task.wait(1)
end
H.setBossBot(false)
return out
