local g=getgenv() local lp=game.Players.LocalPlayer
local RF=game:GetService("ReplicatedStorage"):WaitForChild("Remotes") local P=RF:WaitForChild("PenPetAction")
local ok,list=pcall(function() return P:InvokeServer("list") end)
local pig for _,p in ipairs(list.pen or {}) do if p.name=="Piglet" then pig=p break end end
local out="flag="..tostring(g.LoopXCode_AutoEquipSpeed).." start="..tostring(lp:GetAttribute("MountPetName"))
if pig then P:InvokeServer("equipmount",pig.id) end
task.wait(0.4)
out=out.." | mountedPig="..tostring(lp:GetAttribute("MountPetName"))
task.wait(2)
out=out.." | autoEquipped="..tostring(lp:GetAttribute("MountPetName"))
return out