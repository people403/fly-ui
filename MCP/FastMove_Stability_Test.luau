local Players=game:GetService("Players")
local HttpService=game:GetService("HttpService")
local lp=Players.LocalPlayer
local char=lp.Character
local root=char and char:FindFirstChild("HumanoidRootPart")
local out={}
out.start=tostring(root.Position)
-- walk to outside first (small steps)
local p=root.Position; local g=0
while p.Z > -12 and g<800 do p=Vector3.new(p.X,root.Position.Y,p.Z-2); root.CFrame=CFrame.new(p); g+=1; task.wait(0.03) end
out.outside=tostring(root.Position)
-- fast 6 studs / 0.04 for 2.5s
local p2=root.Position; local steps=0
for i=1,60 do
  p2=Vector3.new(p2.X,root.Position.Y,p2.Z-6)
  root.CFrame=CFrame.new(p2)
  steps+=1
  task.wait(0.04)
end
out.afterFast=tostring(root.Position)
task.wait(1.0)
out.hold1=tostring(root.Position)
task.wait(1.5)
out.hold2=tostring(root.Position)
return HttpService:JSONEncode(out)