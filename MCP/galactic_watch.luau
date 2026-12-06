local H=getgenv().ElenaHub
local p=game.Players.LocalPlayer
H.setBossBot(false)
H.setBossBotMap(2)
H.setSuperSpeed(0.5)
local out={}
local i=0
while i<18 do
  task.wait(0.8)
  i+=1
  local h=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
  local s=H.bossBotStats()
  local vel=(h and (h.AssemblyLinearVelocity.Magnitude or 0) or 0)
  table.insert(out,{
    t=i,zone=not not p:GetAttribute('ZoneBossActive'),
    pos=h and tostring(h.Position) or 'none',
    vel=math.floor(vel+0.5),
    target=s.target,last=s.last,cycles=s.cycles,
  })
end
H.setBossBot(false)
return out
