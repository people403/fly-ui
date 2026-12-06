local H=game:GetService("HttpService") local g=getgenv() local lp=game.Players.LocalPlayer
local RF=game:GetService("ReplicatedStorage"):WaitForChild("Remotes")
local Mount=RF:WaitForChild("Mount") local P=RF:WaitForChild("PenPetAction")
local function snap(t) return t.."|Mount="..tostring(lp:GetAttribute("Mount")).." MountId="..tostring(lp:GetAttribute("MountId")).." Name="..tostring(lp:GetAttribute("MountPetName")) end
local out={}
local ok,list=pcall(function() return P:InvokeServer("list") end)
local pig for _,p in ipairs(list.pen or {}) do if p.name=="Piglet" then pig=p break end end
if not pig then for _,p in ipairs(list.bag or {}) do if p.name=="Piglet" then pig=p break end end end
if pig then
 pcall(function() P:InvokeServer("equipmount",pig.id) end) task.wait(0.2)
 pcall(function() Mount:InvokeServer(pig.id,true) end) task.wait(0.4)
end
out[#out+1]=snap("afterRideSlow")
g.LoopXCode_AutoEquipSpeed=true
task.wait(4)
out[#out+1]=snap("afterAuto4s")
return table.concat(out," || ")