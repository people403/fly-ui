local p=game.Players.LocalPlayer
local h=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
local portal=workspace.GalacticBossPortal
local goal=portal:GetModelCFrame().Position+Vector3.new(0,4,0)
H_god= getgenv().ElenaHub
H_god.godSync()
h.CFrame=CFrame.new(goal)*(h.CFrame-h.Position)
task.wait(0.3)
local prompt=portal:FindFirstChild('JoinGalacticBoss',true)
local ok=pcall(function() fireproximityprompt(prompt) end)
local t0=os.clock()
while os.clock()-t0<10 and not p:GetAttribute('ZoneBossActive') do task.wait(0.2) end
return {ok=ok, zone=not not p:GetAttribute('ZoneBossActive'), pos=tostring(h.Position)}
