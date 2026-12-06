local p=game.Players.LocalPlayer
local H=getgenv().ElenaHub
local h=p.Character.HumanoidRootPart
local portal=workspace.GalacticBossPortal
local goal=portal:GetModelCFrame().Position+Vector3.new(0,4,0)
H.godSync()
h.CFrame=CFrame.new(goal)*(h.CFrame-h.Position)
h.AssemblyLinearVelocity=Vector3.zero
H.godSync()
task.wait(0.15)
local prompt=portal:FindFirstChild('JoinGalacticBoss',true)
local ok=pcall(function() fireproximityprompt(prompt) end)
local t0=os.clock()
while os.clock()-t0<10 and not p:GetAttribute('ZoneBossActive') do task.wait(0.2) end
return {ok=ok, zone=not not p:GetAttribute('ZoneBossActive'), pos=tostring(h.Position)}
