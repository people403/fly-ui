local H=getgenv().ElenaHub local p=game.Players.LocalPlayer local function zone() return not not p:GetAttribute('ZoneBossActive') end
local out={}
H.setBossBot(false) task.wait(0.5)
out.z0=zone()
H.setBossBotMap(1)
H.setBossBot(true)
local t0=os.clock()
while os.clock()-t0<8 and not zone() do task.wait(0.05) end
out.entrySec=os.clock()-t0
out.zone=zone()
local h=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
out.pos=h and tostring(h.Position) or 'none'
out.last=H.bossBotStats().last
H.setBossBot(false)
return out
