local HttpService=game:GetService("HttpService")
local Players=game:GetService("Players")
local lp=Players.LocalPlayer
local Rem=game:GetService("ReplicatedStorage").Remotes
local PC=require(game:GetService("ReplicatedStorage"):WaitForChild("Module"):WaitForChild("PetConfig"))
local out={}
local function list() local ok,r=pcall(function() return Rem.PenPetAction:InvokeServer("list") end); if ok then return r end return {err=tostring(r)} end
local L=list()
out.listOk = L.ok~=nil
local all={}
for _,p in ipairs(L.pen or {}) do all[#all+1]={id=p.id,name=p.name,display=p.display,place="pen",speed=tostring((function() local ok,c=pcall(function() return PC.Get(p.name) end) if ok and type(c)=="table" then return c.Speed end return "?" end)())} end
for _,p in ipairs(L.bag or {}) do all[#all+1]={id=p.id,name=p.name,display=p.display,place="bag",speed=tostring((function() local ok,c=pcall(function() return PC.Get(p.name) end) if ok and type(c)=="table" then return c.Speed end return "?" end)())} end
table.sort(all,function(a,b) return tonumber(a.speed) > tonumber(b.speed) end)
out.top=all[1]
out.top5={}
for i=1,math.min(5,#all) do out.top5[#out.top5+1]=all[i].display.."("..all[i].speed..","..all[i].place..")" end
out.mountBefore=tostring(lp:GetAttribute("MountPetName"))
if all[1] then
  local ok,res=pcall(function() return Rem.PenPetAction:InvokeServer("equipmount", all[1].id) end)
  out.equipOk=ok
  if type(res)=="table" then local kv={} for k,v in pairs(res) do kv[tostring(k)]=(type(v)=="table" and "{table}" or tostring(v)) end out.equipRes=kv else out.equipRes=tostring(res) end
  task.wait(0.8)
  out.mountAfter=tostring(lp:GetAttribute("MountPetName"))
  out.mountId=tostring(lp:GetAttribute("Mount"))
end
return HttpService:JSONEncode(out)