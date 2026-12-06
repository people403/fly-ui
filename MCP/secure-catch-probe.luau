
local Players=game:GetService("Players") local RS=game:GetService("ReplicatedStorage") local p=Players.LocalPlayer
local function st() local h=p.Character and p.Character:FindFirstChild("HumanoidRootPart") return {carry=p:GetAttribute("Carrying"),pos=h and {math.floor(h.Position.X),math.floor(h.Position.Y),math.floor(h.Position.Z)} or nil} end
job.log("before "..tostring(st().carry))
pcall(function() RS.Remotes.SecureCatch:FireServer() end)
task.wait(1.2)
job.log("after field fire "..tostring(st().carry))
local sz=workspace.PetsGame.SafeZone.SafeZoneArea
local h=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
if h then pcall(function() h.CFrame=CFrame.new(sz.Position+Vector3.new(0,4,0)) end) end
task.wait(1)
pcall(function() RS.Remotes.SecureCatch:FireServer() end)
task.wait(1.2)
job.log("after safe fire "..tostring(st().carry))
return st()
