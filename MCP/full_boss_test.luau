local H=getgenv().ElenaHub
local p=game.Players.LocalPlayer
local out={}
local function hrp() return p.Character and p.Character:FindFirstChild('HumanoidRootPart') end
local function pos() local h=hrp(); return h and tostring(h.Position) or 'none' end
H.setBossBot(false)
H.setBossBotMap(1)
H.setBossBot(true)
local t0=os.clock()
while os.clock()-t0<14 and not p:GetAttribute('ZoneBossActive') do task.wait(0.2) end
out.entered=not not p:GetAttribute('ZoneBossActive')
out.entryPos=pos()
task.wait(5)
out.botAfter5=H.bossBotStats()
out.botPos=pos()
H.setBossBot(false)
task.wait(3.5)
-- simulate the server shoving us back to the hub the way a boss hit does
local h=hrp()
if h then h.CFrame=CFrame.new(0,3,0) * (h.CFrame-h.Position) h.AssemblyLinearVelocity=Vector3.zero end
task.wait(0.8)
out.afterForce=pos()
out.godAfterForce=H.godStats()
return out
