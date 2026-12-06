local H=getgenv().ElenaHub local p=game.Players.LocalPlayer local out={}
H.setBossBot(false)
H.setBossBotMap(2)
H.setBossBot(true)
local t0=os.clock()
local zone=false
while os.clock()-t0<10 and not zone do task.wait(0.05); zone=not not p:GetAttribute('ZoneBossActive') end
out.entrySec=os.clock()-t0
out.zone=zone
out.last=H.bossBotStats().last
out.pos0=(p.Character and p.Character:FindFirstChild('HumanoidRootPart') or nil) and p.Character.HumanoidRootPart.Position or 'none'
out.vel=(p.Character and p.Character:FindFirstChild('HumanoidRootPart') or nil) and p.Character.HumanoidRootPart.AssemblyLinearVelocity.Magnitude or 0
for i=1,20 do
  task.wait(0.8)
  local h=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
  out[i]={t=i,pos=h and tostring(h.Position) or 'none',vel=h and math.floor((h.AssemblyLinearVelocity or Vector3.zero).Magnitude+0.5) or 0,cycles=H.bossBotStats().cycles,last=H.bossBotStats().last,target=H.bossBotStats().target}
end
H.setBossBot(false)
return out
