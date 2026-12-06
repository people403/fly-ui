local H=game:GetService("HttpService") local lp=game.Players.LocalPlayer
local root=lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
local pid=tostring(lp:GetAttribute("RidePen") or lp:GetAttribute("MountId"))
local pet
for _,o in ipairs(workspace:GetDescendants()) do if o:IsA("Model") and tostring(o:GetAttribute("PetId") or "")==pid then pet=o break end end
if not pet then return H:JSONEncode({err="no pet",pid=pid}) end
local part=pet:FindFirstChildWhichIsA("BasePart",true)
local okown,own=pcall(function() return part:GetNetworkOwner() end)
local out={owner=okown and tostring(own) or "err",pet0=part and tostring(part.Position),root0=root and tostring(root.Position)}
local target=pet:GetPivot()+Vector3.new(0,0,-250)
pcall(function() pet:PivotTo(target) end)
task.wait(0.5)
out.pet05=part and tostring(part.Position) out.root05=root and tostring(root.Position)
task.wait(2)
out.pet25=part and tostring(part.Position) out.root25=root and tostring(root.Position)
out.mount=tostring(lp:GetAttribute("Mount")) out.ridePen=tostring(lp:GetAttribute("RidePen"))
return H:JSONEncode(out)