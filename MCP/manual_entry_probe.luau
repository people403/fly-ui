local H=getgenv().ElenaHub
local p=game.Players.LocalPlayer
local portal=workspace.VolcanoBossPortal
local vortex=portal:FindFirstChild('Portal_Vortex') or portal:FindFirstChildWhichIsA('BasePart',true)
local goal=vortex and vortex.Position+Vector3.new(0,9.5,0) or portal:GetModelCFrame().Position+Vector3.new(0,4,0)
local h=p.Character.HumanoidRootPart
H.godSync()
h.CFrame=CFrame.new(goal)*(h.CFrame-h.Position)
h.AssemblyLinearVelocity=Vector3.zero
H.godSync()
task.wait(0.2)
local prompt=portal:FindFirstChild('JoinVolcanoBoss',true)
local out={goal=tostring(goal),prompt=not not prompt}
fireproximityprompt(prompt)
local t0=os.clock()
while os.clock()-t0<10 and not p:GetAttribute('ZoneBossActive') do
  h.CFrame=CFrame.new(goal)*(h.CFrame-h.Position)
  h.AssemblyLinearVelocity=Vector3.zero
  task.wait(0.1)
end
out.zone=not not p:GetAttribute('ZoneBossActive')
out.pos=tostring(h.Position)
if not out.zone then
  local r=game.ReplicatedStorage.SlashGameplay.ZoneBossRequest
  local ok,res=pcall(function() return r:InvokeServer('Join') end)
  out.join={ok=ok,res=res}
end
return out
