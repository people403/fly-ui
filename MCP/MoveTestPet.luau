local H=game:GetService("HttpService") local lp=game.Players.LocalPlayer
local root=lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
local pid=tostring(lp:GetAttribute("RidePen") or lp:GetAttribute("MountId"))
local out={pid=pid,rootBefore=root and tostring(root.Position)}
local pet
for _,o in ipairs(workspace:GetDescendants()) do if o:IsA("Model") and tostring(o:GetAttribute("PetId") or "")==pid then pet=o break end end
if not pet then return H:JSONEncode({err="no pet"}) end
local part=pet:FindFirstChildWhichIsA("BasePart",true)
out.petBefore=part and tostring(part.Position)
-- gerakin PET model +50 Z (pakai PivotTo / CFrame semua part)
pcall(function() pet:PivotTo(pet:GetPivot()*CFrame.new(0,0,50)) end)
task.wait(0.5)
out.petAfter=part and tostring(part.Position)
out.rootAfter=root and tostring(root.Position)
return H:JSONEncode(out)