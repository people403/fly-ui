local Players=game:GetService("Players")
local HttpService=game:GetService("HttpService")
local lp=Players.LocalPlayer
local char=lp.Character
local root=char and char:FindFirstChild("HumanoidRootPart")
local out={start=tostring(root.Position)}
local p2=root.Position
for i=1,80 do p2=Vector3.new(p2.X,root.Position.Y,p2.Z-3); root.CFrame=CFrame.new(p2); task.wait(0.03) end
out.afterFast=tostring(root.Position)
task.wait(1.0); out.hold1=tostring(root.Position)
task.wait(1.5); out.hold2=tostring(root.Position)
return HttpService:JSONEncode(out)