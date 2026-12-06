local H=game:GetService("HttpService") local lp=game.Players.LocalPlayer
local RF=game:GetService("ReplicatedStorage") local M=RF:WaitForChild("Module")
local PC=require(M:WaitForChild("PetConfig")) local MC=require(M:WaitForChild("MountConfig"))
local out={pets={}}
local names={"MagmaRhino","IceDragon","Pufferfish","Crab","FlameBull","MagmaSnail","GroveTortoise","CrocodileKing","PolarBear","Salamander","Bunny","Piglet"}
for _,n in ipairs(names) do
 local ok,c=pcall(function() return PC.Get(n) end)
 local tier=ok and c and tostring(PC.GetTier(c) or c.Tier or "Common") or "?"
 local cfgSpeed=ok and c and tonumber(c.Speed) or 0
 local okM,mnt=pcall(function() return MC.GetMount(n) end)
 local disp=0 pcall(function() disp=MC.DisplaySpeed(mnt) end)
 local fam=okM and mnt and tostring(mnt.Family or "?") or "?"
 out.pets[#out.pets+1]={name=n,tier=tier,cfgSpeed=cfgSpeed,displaySpeed=disp,family=fam,mountFound=okM and mnt~=nil}
end
return H:JSONEncode(out)