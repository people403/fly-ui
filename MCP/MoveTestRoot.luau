local H=game:GetService("HttpService") local g=getgenv() local lp=game.Players.LocalPlayer
local root=lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
local pid=tostring(lp:GetAttribute("RidePen") or lp:GetAttribute("MountId"))
local out={pid=pid,rootBefore=root and tostring(root.Position),found={}}
-- cari model pet yang dipakai (PetId / name)
local pet
for _,o in ipairs(workspace:GetDescendants()) do
 if o:IsA("Model") then
  local id=tostring(o:GetAttribute("PetId") or "")
  if id==pid or o.Name==tostring(lp:GetAttribute("Mount")) then pet=o break end
 end
end
out.petFound=pet~=nil
if pet then local p=pet:FindFirstChildWhichIsA("BasePart",true) out.petBefore=p and tostring(p.Position) out.petName=pet.Name out.petParent=pet.Parent and pet.Parent.Name end
-- test A: gerakin ROOT saja +40 Z
if root then local p0=root.Position pcall(function() root.CFrame=CFrame.new(p0+Vector3.new(0,0,40)) end) task.wait(0.4) local p1=root.Position out.testRoot={moved=(p1-p0).Magnitude,after=tostring(p1)} end
if pet then local p=pet:FindFirstChildWhichIsA("BasePart",true) out.petAfterRoot=p and tostring(p.Position) end
return H:JSONEncode(out)