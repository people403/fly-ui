local H=game:GetService("HttpService") local g=getgenv() local lp=game.Players.LocalPlayer
local S=g.LoopXCode_StealCfg
-- matiin semua loop background
g.LoopXCode_ApplyAutoSteal(false) g.LoopXCode_AutoEquipSpeed=false
task.wait(0.5)
-- pasang mount segar
g.LoopXCode_AutoEquipSpeed=true pcall(g.LoopXCode_EquipBestSpeed) task.wait(1) g.LoopXCode_AutoEquipSpeed=false
local root=lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
local pid=tostring(lp:GetAttribute("RidePen") or lp:GetAttribute("MountId"))
local pet
for _,o in ipairs(workspace:GetDescendants()) do if o:IsA("Model") and tostring(o:GetAttribute("PetId") or "")==pid then pet=o break end end
if not pet then return H:JSONEncode({err="no pet",pid=pid,mount=tostring(lp:GetAttribute("Mount"))}) end
local pivot0=pet:GetPivot()
local out={pid=pid,mount=tostring(lp:GetAttribute("Mount")),pivot0=tostring(pivot0.Position),root0=root and tostring(root.Position)}
local target=CFrame.new(pivot0.Position+Vector3.new(0,0,-300))
pcall(function() pet:PivotTo(target) end)
task.wait(0.6)
out.pivot06=tostring(pet:GetPivot().Position) out.root06=root and tostring(root.Position)
task.wait(2)
out.pivot26=tostring(pet:GetPivot().Position) out.root26=root and tostring(root.Position)
out.mountEnd=tostring(lp:GetAttribute("Mount"))
return H:JSONEncode(out)