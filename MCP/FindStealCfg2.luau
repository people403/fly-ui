local H=game:GetService("HttpService")
local seen={}
local found
local n=0
for _,v in ipairs(getreg()) do
  if type(v)=="table" and not seen[v] then
    seen[v]=true n+=1
    local ok,a,b,c=pcall(function() return v.FilterMode, v.MinWeight, v.CustomPet, v.Enabled end)
    if ok and a~=nil and b~=nil and c~=nil then found=v break end
  end
end
if not found then return H:JSONEncode({err="no cfg",scanned=n}) end
local o={}
pcall(function()
 o.Enabled=found.Enabled o.Busy=found.Busy o.FilterMode=found.FilterMode o.Rarity=found.Rarity o.MinWeight=found.MinWeight o.CustomPet=found.CustomPet o.Priority=found.Priority o.ReelMode=found.ReelMode
end)
o.scanned=n
return H:JSONEncode(o)