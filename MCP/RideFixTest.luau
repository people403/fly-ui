local H=game:GetService("HttpService") local g=getgenv() local lp=game.Players.LocalPlayer local S=g.LoopXCode_StealCfg
local out={}
-- 1. mount dulu, nyalain autoEquip
g.LoopXCode_AutoEquipSpeed=true pcall(g.LoopXCode_EquipBestSpeed) task.wait(0.8)
out.mountBefore=tostring(lp:GetAttribute("Mount"))
-- 2. auto steal ON -> mount harus TETAP
g.LoopXCode_ApplyAutoSteal(true) task.wait(0.7)
out.onMount=tostring(lp:GetAttribute("Mount")) out.onAutoEquip=tostring(g.LoopXCode_AutoEquipSpeed) out.onEnabled=tostring(S.Enabled)
-- 3. matiin, state bersih
g.LoopXCode_ApplyAutoSteal(false) task.wait(0.4)
out.offMount=tostring(lp:GetAttribute("Mount")) out.offEnabled=tostring(S.Enabled)
-- 4. cek step 6 jalan pas mount
local root=lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
if root then local p0=root.Position for i=1,10 do pcall(function() root.CFrame=CFrame.new(root.Position+Vector3.new(0,0,-6)) end) task.wait(0.04) end out.stepMoved=(root.Position-p0).Magnitude out.stepMount=tostring(lp:GetAttribute("Mount")) end
return H:JSONEncode(out)