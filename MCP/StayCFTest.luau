local H=game:GetService("HttpService") local g=getgenv() local lp=game.Players.LocalPlayer
local S=g.LoopXCode_StealCfg g.LoopXCode_ApplyAutoSteal(false) g.LoopXCode_AutoEquipSpeed=false
local root=lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
local id=tostring(lp:GetAttribute("MountId") or "")
local RF=game:GetService("ReplicatedStorage") local M=RF:WaitForChild("Remotes"):WaitForChild("Mount")
local out={id=id,p0=root and tostring(root.Position),mount0=tostring(lp:GetAttribute("Mount"))}
local target=CFrame.new(Vector3.new(5,7,-200))
local ok,res=pcall(function() return M:InvokeServer(id,true,target) end)
out.invokeOk=ok out.invokeRes=tostring(res)
task.wait(0.8)
out.p08=root and tostring(root.Position)
task.wait(2)
out.p28=root and tostring(root.Position)
out.mount=tostring(lp:GetAttribute("Mount")) out.ridePen=tostring(lp:GetAttribute("RidePen"))
return H:JSONEncode(out)