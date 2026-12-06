local H=game:GetService("HttpService") local g=getgenv() local lp=game.Players.LocalPlayer
local RF=game:GetService("ReplicatedStorage"):WaitForChild("Remotes")
local Mount=RF:WaitForChild("Mount")
local function snap(t) return t.."|Mount="..tostring(lp:GetAttribute("Mount")).." MountId="..tostring(lp:GetAttribute("MountId")).." MountPet="..tostring(lp:GetAttribute("MountPetName")) end
local out={}
out[#out+1]=snap("start flag="..tostring(g.LoopXCode_AutoEquipSpeed))
pcall(function() Mount:InvokeServer("",true) end)
task.wait(0.4)
out[#out+1]=snap("afterDismount")
g.LoopXCode_AutoEquipSpeed=true
pcall(g.LoopXCode_EquipBestSpeed)
task.wait(1.2)
out[#out+1]=snap("afterAuto1.2s")
task.wait(3)
out[#out+1]=snap("afterAuto4s")
return table.concat(out," || ")