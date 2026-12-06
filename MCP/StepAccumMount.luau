local H=game:GetService("HttpService") local g=getgenv() local lp=game.Players.LocalPlayer
g.LoopXCode_ApplyAutoSteal(false) g.LoopXCode_AutoEquipSpeed=true pcall(g.LoopXCode_EquipBestSpeed) task.wait(1) g.LoopXCode_AutoEquipSpeed=false
local root=lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
if not root then return H:JSONEncode({err="no root"}) end
local out={mount=tostring(lp:GetAttribute("Mount")),p0=tostring(root.Position),steps={}}
local p0=root.Position
-- step 6 stud / 0.04s, 25x = 150 stud total, arah -Z
for i=1,25 do
 local cur=root.Position
 pcall(function() root.CFrame=CFrame.new(cur+Vector3.new(0,0,-6)) end)
 task.wait(0.04)
 if i%5==0 then out.steps[#out.steps+1]={i=i,p=tostring(root.Position),dist=(root.Position-p0).Magnitude} end
end
out.total=(root.Position-p0).Magnitude out.mountEnd=tostring(lp:GetAttribute("Mount"))
return H:JSONEncode(out)