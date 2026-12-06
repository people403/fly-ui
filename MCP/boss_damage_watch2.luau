local H=getgenv().ElenaHub
local p=game.Players.LocalPlayer
local function hp()
  local f=workspace:FindFirstChild('VolcanoBossFight')
  local b=f and f:FindFirstChild('FurnaceDragonBoss',true)
  return b and tonumber(b:GetAttribute('Health')) or nil
end
H.setBossBot(false)
H.setBossBotMap(2)
H.setBossBot(true)
local t0=os.clock()
while os.clock()-t0<22 and not p:GetAttribute('ZoneBossActive') do task.wait(0.25) end
local out={zone=not not p:GetAttribute('ZoneBossActive'),before=hp()}
for i=1,8 do task.wait(1); out[i]={t=i,hp=hp(),cycles=H.bossBotStats().cycles,last=H.bossBotStats().last} end
out.after=hp()
if out.before and out.after then out.dealt=out.before-out.after end
H.setBossBot(false)
return out
