local H=game:GetService("HttpService") local g=getgenv() local lp=game.Players.LocalPlayer
local root=lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
local out={beforeMount=tostring(lp:GetAttribute("Mount")),beforeAutoEquip=tostring(g.LoopXCode_AutoEquipSpeed)}
g.LoopXCode_AutoEquipSpeed=false pcall(g.LoopXCode_DismountPet) task.wait(0.4)
out.afterDismount=tostring(lp:GetAttribute("Mount"))
if root then local p=root.Position root.CFrame=CFrame.new(p+Vector3.new(0,0,30)) task.wait(0.2) local q=root.Position out.moveNoMount=(q-p).Magnitude end
return H:JSONEncode(out)