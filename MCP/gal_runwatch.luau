local H=getgenv().ElenaHub local p=game.Players.LocalPlayer local function zone() return not not p:GetAttribute('ZoneBossActive') end local out={}
H.setBossBot(false) task.wait(0.5)
out.z0=zone()
H.setBossBotMap(1)
H.setBossBot(true)
local t0=os.clock()
while os.clock()-t0<8 and not zone() do task.wait(0.05) end
out.entrySec=os.clock()-t0
out.zone=zone()
for i=1,20 do
  task.wait(0.9)
  local h=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
  local hum=p.Character and p.Character:FindFirstChild('Humanoid')
  local s=H.bossBotStats()
  out[i]={t=i,pos=h and tostring(h.Position) or 'none',y=h and math.floor(h.Position.Y*10)/10 or 0,ws=hum and hum.WalkSpeed or 0,last=s.last,cycles=s.cycles,atk=s.attack}
end
H.setBossBot(false)
return out
