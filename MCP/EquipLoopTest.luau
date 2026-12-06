local g=getgenv() local lp=game.Players.LocalPlayer
local RF=game:GetService("ReplicatedStorage"):WaitForChild("Remotes") local P=RF:WaitForChild("PenPetAction")
local ok,list=pcall(function() return P:InvokeServer("list") end)
local pig for _,p in ipairs(list.pen or {}) do if p.name=="Piglet" then pig=p break end end
if pig then P:InvokeServer("equipmount",pig.id) task.wait(0.4) end
local out="before="..tostring(lp:GetAttribute("MountPetName"))
g.LoopXCode_AutoEquipSpeed=true
task.wait(3)
out=out.." | after3s="..tostring(lp:GetAttribute("MountPetName"))
-- mount piglet lagi, loop harus balikin
if pig then P:InvokeServer("equipmount",pig.id) task.wait(0.3) end
out=out.." | remountPig="..tostring(lp:GetAttribute("MountPetName"))
task.wait(3)
out=out.." | autoRecover="..tostring(lp:GetAttribute("MountPetName"))
g.LoopXCode_AutoEquipSpeed=false
return out