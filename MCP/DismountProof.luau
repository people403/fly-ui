local H=game:GetService("HttpService") local g=getgenv() local lp=game.Players.LocalPlayer
local RF=game:GetService("ReplicatedStorage"):WaitForChild("Remotes")
local Mount=RF:WaitForChild("Mount")
local function snap(t) return t.."|Mount="..tostring(lp:GetAttribute("Mount")).." MountId="..tostring(lp:GetAttribute("MountId")).." Name="..tostring(lp:GetAttribute("MountPetName")) end
local out={}
g.LoopXCode_AutoEquipSpeed=false
task.wait(0.2)
pcall(function() Mount:InvokeServer("",true) end)
task.wait(0.5)
out[#out+1]=snap("dismount flagOFF")
g.LoopXCode_AutoEquipSpeed=true
pcall(g.LoopXCode_EquipBestSpeed)
task.wait(0.8)
out[#out+1]=snap("auto ON again")
return table.concat(out," || ")