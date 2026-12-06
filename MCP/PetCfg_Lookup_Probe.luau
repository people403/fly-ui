local H=game:GetService("HttpService")
local RS=game:GetService("ReplicatedStorage")
local Rem=RS.Remotes
local PC=require(RS.Module.PetConfig)
local out={tests={}}
local ok,L=pcall(function() return Rem.PenPetAction:InvokeServer("list") end)
if ok and type(L)=="table" then
  local names={}
  for _,p in ipairs(L.pen or {}) do names[#names+1]={n=p.name,d=p.display} end
  for _,p in ipairs(L.bag or {}) do names[#names+1]={n=p.name,d=p.display} end
  for i=1,math.min(5,#names) do
    local nm=names[i].n
    local a,b=pcall(function() return PC.Get(nm) end)
    local c,d=pcall(function() return PC.Pets and PC.Pets[nm] end)
    local e,f=pcall(function() return PC.Pets and PC.Pets[names[i].d] end)
    out.tests[#out.tests+1]={name=nm, disp=names[i].d, getOk=a, getSpeed=(type(b)=="table" and tostring(b.Speed) or "nil"), petsOk=c, petsSpeed=(type(d)=="table" and tostring(d.Speed) or "nil"), dispPetsOk=e, dispSpeed=(type(f)=="table" and tostring(f.Speed) or "nil")}
  end
end
return H:JSONEncode(out)