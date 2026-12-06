local p=game.Players.LocalPlayer
local H=getgenv().ElenaHub
local portal=workspace.CyberBossPortal
local goal=portal:GetModelCFrame().Position+Vector3.new(0,4,0)
local h=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
H.godSync()
h.CFrame=CFrame.new(goal)*(h.CFrame-h.Position)
task.wait(0.3)
local prompt=portal:FindFirstChildWhichIsA('ProximityPrompt',true)
local ok=pcall(function() fireproximityprompt(prompt) end)
local t0=os.clock()
while os.clock()-t0<12 and not p:GetAttribute('ZoneBossActive') do task.wait(0.2) end
return {ok=ok, zone=not not p:GetAttribute('ZoneBossActive'), pos=tostring(h.Position), prompt=prompt.Name}
