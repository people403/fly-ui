local H=game:GetService("HttpService") local g=getgenv() local lp=game.Players.LocalPlayer local S=g.LoopXCode_StealCfg
local root=lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") local hum=lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
local out={}
-- buktikan Safe vs Fast beda (dari reelDuration via perilaku & config)
local RF=game:GetService("ReplicatedStorage") local CC=require(RF:WaitForChild("Module"):WaitForChild("CaptureConfig"))
out.reelSafeCfg=CC.Reel and tostring(CC.Reel.TIME) or "?"
-- mode default
out.mode=tostring(S.ReelMode)
-- simulasi bos launch: paksa FallingDown + velocity, lihat apakah recover
if root and hum then
 pcall(function() hum:ChangeState(Enum.HumanoidStateType.FallingDown) root.AssemblyLinearVelocity=Vector3.new(0,80,0) end)
 task.wait(0.3)
 out.stateAfter=tostring(hum:GetState())
 out.velAfter=tostring(root.AssemblyLinearVelocity.Magnitude)
end
-- bersihin: mode Safe, auto steal OFF, mount tetap
S.ReelMode="Safe" g.LoopXCode_ApplyAutoSteal(false) g.LoopXCode_AutoEquipSpeed=true task.wait(0.3)
out.final={steal=tostring(S.Enabled),mode=tostring(S.ReelMode),mount=tostring(lp:GetAttribute("Mount")),autoEquip=tostring(g.LoopXCode_AutoEquipSpeed)}
return H:JSONEncode(out)