local H=game:GetService("HttpService") local lp=game.Players.LocalPlayer
local RF=game:GetService("ReplicatedStorage") local M=RF:WaitForChild("Module")
local PC=require(M:WaitForChild("PetConfig")) local MC=require(M:WaitForChild("MountConfig"))
local okMut,MUT=pcall(function() return require(M:WaitForChild("MutationConfig")) end)
local Remotes=RF:WaitForChild("Remotes")
local okL,list=pcall(function() return Remotes.PenPetAction:InvokeServer("list") end)
local out={mutOk=okMut,listOk=okL,pets={}}
if okL and type(list)=="table" then
 for _,grp in ipairs({"pen","bag"}) do
  for _,p in ipairs(list[grp] or {}) do
   local cfg=PC.Get(p.name)
   local mnt=MC.GetMount(p.name)
   local sz=p.size or p.Size
   local mut=p.mutation or p.Mutation
   local mult=1 pcall(function() mult=PC.SpeedMult(sz) end)
   local bonus=1 pcall(function() bonus=MUT and MUT.SpeedBonus(mut) or 1 end)
   local speed=MC.PetSpeed(mnt,sz,mut)
   local keys={} for k,v in pairs(p) do keys[#keys+1]=k.."="..tostring(v) end
   out.pets[#out.pets+1]={grp=grp,name=tostring(p.name),id=tostring(p.id),size=tostring(sz),mutation=tostring(mut),cfgSpeed=cfg and cfg.Speed,rawSpeed=speed,display=MC.DisplaySpeed(speed),mult=mult,bonus=bonus,fields=table.concat(keys,"|")}
  end
 end
end
return H:JSONEncode(out)