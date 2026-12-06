local H=game:GetService("HttpService") local g=getgenv() local lp=game.Players.LocalPlayer
-- pasang mount tercepat
pcall(g.LoopXCode_EquipBestSpeed) task.wait(1)
local root=lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
local out={mount=tostring(lp:GetAttribute("Mount")),mountId=tostring(lp:GetAttribute("MountId")),ridePen=tostring(lp:GetAttribute("RidePen")),pos=root and tostring(root.Position),cons={}}
-- cari constraint/weld di char
if lp.Character then
 for _,o in ipairs(lp.Character:GetDescendants()) do
  if o:IsA("Constraint") or o:IsA("JointInstance") or o:IsA("Motor6D") then
   if out.con[#out.con]<12 then out.con[#out.con+1]={name=o.Name,class=o.ClassName,p0=o.Part0 and o.Part0.Name,p1=o.Part1 and o.Part1.Name} end
  end
 end
end
return H:JSONEncode(out)