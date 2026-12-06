local H=game:GetService("HttpService") local g=getgenv() local lp=game.Players.LocalPlayer
local out={before={mount=tostring(lp:GetAttribute("Mount")),id=tostring(lp:GetAttribute("MountId"))}}
-- jalankan deteksi & equip terbaru
pcall(g.LoopXCode_EquipBestSpeed) task.wait(1.2)
out.after={mount=tostring(lp:GetAttribute("Mount")),id=tostring(lp:GetAttribute("MountId")),size=tostring(lp:GetAttribute("MountSize")),mut=tostring(lp:GetAttribute("MountMutation"))}
-- hitung ulang kandidat tercepat pakai rumus game untuk bukti
local RF=game:GetService("ReplicatedStorage") local M=RF:WaitForChild("Module")
local PC=require(M:WaitForChild("PetConfig")) local MC=require(M:WaitForChild("MountConfig"))
local list=RF:WaitForChild("Remotes").PenPetAction:InvokeServer("list")
local best,bname,bsp=nil,nil,-1
for _,grp in ipairs({"pen","bag"}) do for _,p in ipairs(list[grp] or {}) do
 local cfg=PC.Get(p.name) local sp=MC.PetSpeed(cfg,tonumber(p.size) or 1,p.mutation)
 if sp>bsp then bsp=sp best=p.id bname=p.name end
end end
out.expected={id=tostring(best),name=tostring(bname),speed=bsp}
out.match=(out.after.id==out.expected.id)
return H:JSONEncode(out)