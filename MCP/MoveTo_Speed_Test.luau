local Players=game:GetService("Players")
local HttpService=game:GetService("HttpService")
local lp=Players.LocalPlayer
local char=lp.Character
local root=char and char:FindFirstChild("HumanoidRootPart")
local hum=char and char:FindFirstChildOfClass("Humanoid")
local out={start=tostring(root.Position), ws0=hum.WalkSpeed}
hum.WalkSpeed=180
local target=Vector3.new(root.Position.X, root.Position.Y, root.Position.Z-250)
hum:MoveTo(target)
for i=1,30 do task.wait(0.1) end
out.after=tostring(root.Position)
out.ws1=hum.WalkSpeed
task.wait(1.0)
out.hold1=tostring(root.Position)
hum.WalkSpeed=49.6
return HttpService:JSONEncode(out)