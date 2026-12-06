local H=getgenv().ElenaHub local p=game.Players.LocalPlayer local function zone() return not not p:GetAttribute('ZoneBossActive') end local out={}
H.setBossBot(false) task.wait(0.3)
H.setBossBotMap(1)
H.setBossBot(true)
local t0=os.clock()
while os.clock()-t0<8 and not zone() do task.wait(0.05) end
out.entrySec=os.clock()-t0
local h=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
out.pos=h and tostring(h.Position) or 'none'
H.setBossBot(true)
for i=1,16 do task.wait(1) local s=H.bossBotStats() local h=p.Character and p.Character:FindFirstChild('HumanoidRootPart') out[i]={t=i,pos=h and tostring(h.Position) or 'none',vel=h and math.floor((h.AssemblyLinearVelocity or Vector3.zero).Magnitude+0.5) or 0,last=s.last,cycles=s.cycles,atk=s.attack} end
H.setBossBot(false)
return out
