local H=getgenv().ElenaHub
local p=game.Players.LocalPlayer
H.setBossBot(false)
H.setBossBotMap(2)
H.setBossBot(true)
local out={}
for i=1,22 do
  local h=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
  local s=H.bossBotStats()
  local fight=workspace:FindFirstChild('VolcanoBossFight')
  local hp=nil
  local boss=fight and fight:FindFirstChild('FurnaceDragonBoss',true)
  if boss then
    if boss:IsA('BasePart') then hp=boss:GetAttribute('Health') or boss:GetAttribute('HP') end
    local hum=boss:FindFirstChildOfClass('Humanoid')
    if hum then hp=hum.Health end
  end
  out[i]={t=i,zone=not not p:GetAttribute('ZoneBossActive'),pos=h and tostring(h.Position) or 'none',target=s.target,last=s.last,cycles=s.cycles,hp=hp}
  task.wait(1)
end
H.setBossBot(false)
return out
