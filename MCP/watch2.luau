local H=getgenv().ElenaHub
local p=game.Players.LocalPlayer
H.setBossBot(false)
H.setBossBotMap(2)
local out={}
H.setBossBot(true)
for i=1,20 do
  task.wait(1)
  local s=H.bossBotStats()
  local h=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
  table.insert(out,{t=i,on=s.on,last=s.last,target=s.target,cycles=s.cycles,pos=h and tostring(h.Position) or 'none'})
end
H.setBossBot(false)
return out
