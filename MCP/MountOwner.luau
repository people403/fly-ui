local H=game:GetService("HttpService") local lp=game.Players.LocalPlayer
local root=lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
local out={mount=tostring(lp:GetAttribute("Mount")),mountId=tostring(lp:GetAttribute("MountId")),ridePen=tostring(lp:GetAttribute("RidePen")),rootPos=root and tostring(root.Position),mountModels={}}
if root then local ok,own=pcall(function() return root:GetNetworkOwner() end) out.owner=ok and tostring(own) or "err" end
for _,o in ipairs(workspace:GetDescendants()) do
 if o:IsA("Model") then
  local pid=o:GetAttribute("PetId")
  if o.Name==tostring(lp:GetAttribute("Mount")) or (pid and tostring(pid)==tostring(lp:GetAttribute("MountId"))) then
   local p=o:FindFirstChildWhichIsA("BasePart",true)
   out.mountModels[#out.mountModels+1]={name=o.Name,parent=o.Parent and o.Parent.Name,pos=p and tostring(p.Position),pid=tostring(pid)}
  end
 end
end
return H:JSONEncode(out)