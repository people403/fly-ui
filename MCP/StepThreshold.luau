local H=game:GetService("HttpService") local g=getgenv() local lp=game.Players.LocalPlayer
g.LoopXCode_AutoEquipSpeed=true pcall(g.LoopXCode_EquipBestSpeed) task.wait(1) g.LoopXCode_AutoEquipSpeed=false
local root=lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
local out={mount=tostring(lp:GetAttribute("Mount")),tests={}}
for _,sz in ipairs({6,8,10,12,16,24}) do
 local p0=root.Position
 pcall(function() root.CFrame=CFrame.new(p0+Vector3.new(0,0,-sz)) end)
 task.wait(0.3)
 out.tests[#out.tests+1]={step=sz,moved=(root.Position-p0).Magnitude}
 task.wait(0.1)
end
return H:JSONEncode(out)