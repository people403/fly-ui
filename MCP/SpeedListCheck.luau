local H=game:GetService("HttpService") local g=getgenv() local lp=game.Players.LocalPlayer
local RF=game:GetService("ReplicatedStorage") local M=RF:WaitForChild("Module")
local PC=require(M:WaitForChild("PetConfig")) local MC=require(M:WaitForChild("MountConfig"))
local out={}
for attempt=1,3 do
 local ok,list=pcall(function() return RF:WaitForChild("Remotes").PenPetAction:InvokeServer("list") end)
 local cnt={pen=0,bag=0} pcall(function() cnt.pen=#(list.pen or {}) cnt.bag=#(list.bag or {}) end)
 local best,bname,bsp=nil,nil,-1
 if ok and type(list)=="table" then
  for _,grp in ipairs({"pen","bag"}) do for _,p in ipairs(list[grp] or {}) do
   local cfg=PC.Get(p.name) local sp=MC.PetSpeed(cfg,tonumber(p.size) or 1,p.mutation)
   if sp>bsp then bsp=sp best=p.id bname=p.name end
  end end
 end
 out["try"..attempt]={ok=ok,pen=cnt.pen,bag=cnt.bag,id=tostring(best),name=tostring(bname),speed=bsp}
 if best then break end task.wait(0.6)
end
return H:JSONEncode(out)