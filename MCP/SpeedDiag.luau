local H=game:GetService("HttpService") local lp=game.Players.LocalPlayer
local RF=game:GetService("ReplicatedStorage") local M=RF:WaitForChild("Module")
local out={}
-- MountConfig struktur
local okMC,MC=pcall(function() return require(M:WaitForChild("MountConfig")) end)
out.mountConfigOk=okMC
if okMC then
 out.mcKeys={} for k,v in pairs(MC) do if type(v)~="function" then out.mcKeys[#out.mcKeys+1]=k end end
 out.families={} pcall(function() for k,v in pairs(MC.Families or {}) do out.families[k]={speed=tostring(v.Speed),display=v.Display} end end)
end
-- list pet
local R_STEAL=RF:WaitForChild("Remotes") local okL,list=pcall(function() return R_STEAL.PenPetAction:InvokeServer("list") end)
out.listOk=okL out.pets={}
if okL and type(list)=="table" then
 for _,grp in ipairs({"pen","bag"}) do
  for _,pet in ipairs(list[grp] or {}) do
   out.pets[#out.pets+1]={grp=grp,name=tostring(pet.name),id=tostring(pet.id),tier=tostring(pet.tier),rarity=tostring(pet.rarity)}
  end
 end
end
return H:JSONEncode(out)