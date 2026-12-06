local H=getgenv().ElenaHub local p=game.Players.LocalPlayer local out={}
H.setBossBot(true)
task.wait(0.5)
local h=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
local hum=p.Character and p.Character:FindFirstChild('Humanoid')
out.zone=not not p:GetAttribute('ZoneBossActive')
out.pos=h and tostring(h.Position) or 'none'
out.ws=hum and hum.WalkSpeed or nil
out.goddys={} for k,v in pairs(H.godStats()) do out.goddys[tostring(k)]=v end
out.boss=H.bossBotStats()
H.setBossBot(false)
return out
