local H=game:GetService("HttpService") local g=getgenv() local lp=game.Players.LocalPlayer local S=g.LoopXCode_StealCfg
local out={}
-- nyalain steal (busy loop jalan -> recoverFromBoss aktif tiap tick)
g.LoopXCode_ApplyAutoSteal(true) task.wait(0.4)
out.busy=tostring(S.Busy)
local root=lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") local hum=lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
if root and hum then
 pcall(function() hum:ChangeState(Enum.HumanoidStateType.FallingDown) root.AssemblyLinearVelocity=Vector3.new(0,120,0) end)
 out.state0=tostring(hum:GetState()) out.vel0=math.floor(root.AssemblyLinearVelocity.Magnitude)
 task.wait(0.5)
 out.state1=tostring(hum:GetState()) out.vel1=math.floor(root.AssemblyLinearVelocity.Magnitude)
end
-- bersihin
g.LoopXCode_ApplyAutoSteal(false) task.wait(0.3)
out.final={steal=tostring(S.Enabled),mount=tostring(lp:GetAttribute("Mount"))}
return H:JSONEncode(out)