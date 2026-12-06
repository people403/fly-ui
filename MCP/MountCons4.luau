local H=game:GetService("HttpService") local g=getgenv() local lp=game.Players.LocalPlayer
pcall(g.LoopXCode_EquipBestSpeed) task.wait(1)
local root=lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
local out={mount=tostring(lp:GetAttribute("Mount")),mountId=tostring(lp:GetAttribute("MountId")),ridePen=tostring(lp:GetAttribute("RidePen")),pos=root and tostring(root.Position),con={}}
if lp.Character then
 for _,o in ipairs(lp.Character:GetDescendants()) do
  if o:IsA("Constraint") or o:IsA("JointInstance") then
   local p0,p1
   pcall(function() p0=o.Part0 and o.Part0.Name or (o.Attachment0 and o.Attachment0.Parent and o.Attachment0.Parent.Name) end)
   pcall(function() p1=o.Part1 and o.Part1.Name or (o.Attachment1 and o.Attachment1.Parent and o.Attachment1.Parent.Name) end)
   if #out.con<14 then out.con[#out.con+1]={name=o.Name,class=o.ClassName,p0=tostring(p0),p1=tostring(p1)} end
  end
 end
end
return H:JSONEncode(out)