local H=game:GetService("HttpService") local g=getgenv() local lp=game.Players.LocalPlayer
local function snap(t) return t.."|Mount="..tostring(lp:GetAttribute("Mount")).." MountId="..tostring(lp:GetAttribute("MountId")).." flag="..tostring(g.LoopXCode_AutoEquipSpeed) end
local out={}
out[#out+1]=snap("start")
-- pastikan naik dulu
g.LoopXCode_AutoEquipSpeed=true pcall(g.LoopXCode_EquipBestSpeed) task.wait(0.8)
out[#out+1]=snap("afterON")
-- matiin lewat dismount function (sama kayak toggle OFF)
g.LoopXCode_AutoEquipSpeed=false pcall(g.LoopXCode_DismountPet) task.wait(0.8)
out[#out+1]=snap("afterOFF")
return table.concat(out," || ")