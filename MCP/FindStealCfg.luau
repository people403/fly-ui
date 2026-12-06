local H=game:GetService("HttpService")
local seen={}
local found
local n=0
for _,v in ipairs(getreg()) do
  if type(v)=="table" and not seen[v] then
    seen[v]=true n+=1
    if v.FilterMode~=nil and v.MinWeight~=nil and v.CustomPet~=nil then found=v break end
  end
end
if not found then return H:JSONEncode({err="no cfg",scanned=n}) end
return H:JSONEncode({Enabled=found.Enabled,Busy=found.Busy,FilterMode=found.FilterMode,Rarity=found.Rarity,MinWeight=found.MinWeight,CustomPet=found.CustomPet,Priority=found.Priority,ReelMode=found.ReelMode,scanned=n})