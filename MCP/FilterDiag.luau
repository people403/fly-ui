local H=game:GetService("HttpService")
local RF=game:GetService("ReplicatedStorage")
local PC=require(RF:WaitForChild("Module"):WaitForChild("PetConfig"))
local CC=require(RF:WaitForChild("Module"):WaitForChild("CaptureConfig"))
local WF=RF:WaitForChild("WildPets")
local out={samples={},rarities={},tiers={}}
local function petCfg(name) local ok,c=pcall(function() return PC.Get(name) end) if ok and type(c)=="table" then return c end end
local function petIncome(c) if not c then return 0 end local ok,v=pcall(function() return CC.GetPetIncome(c) end) if ok and type(v)=="number" then return v end return tonumber(c.Income) or 0 end
local n=0
for _,m in ipairs(WF:GetChildren()) do
 local wid=m:GetAttribute("WildId") local part=m:FindFirstChild("RootPart") or m:FindFirstChildWhichIsA("BasePart",true)
 if wid and part and n<8 then
  local name=tostring(m:GetAttribute("PetName") or m.Name)
  local c=petCfg(name)
  local tier=c and tostring(PC.GetTier(c) or c.Tier or "Common") or "Common"
  out.samples[#out.samples+1]={name=name,rarity=tostring(m:GetAttribute("Rarity") or (c and c.Rarity) or "Common"),tier=tier,income=petIncome(c),kg=m:GetAttribute("Kg")}
  n=n+1
 end
end
return H:JSONEncode(out)