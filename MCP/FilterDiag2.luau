local H=game:GetService("HttpService")
local RF=game:GetService("ReplicatedStorage")
local PC=require(RF:WaitForChild("Module"):WaitForChild("PetConfig"))
local CC=require(RF:WaitForChild("Module"):WaitForChild("CaptureConfig"))
local WF=workspace:WaitForChild("WildPets")
local out={samples={},count=0}
local function petCfg(name) local ok,c=pcall(function() return PC.Get(name) end) if ok and type(c)=="table" then return c end end
local function petIncome(c) if not c then return 0 end local ok,v=pcall(function() return CC.GetPetIncome(c) end) if ok and type(v)=="number" then return v end return tonumber(c.Income) or 0 end
for _,m in ipairs(WF:GetChildren()) do
 local wid=m:GetAttribute("WildId") local part=m:FindFirstChild("RootPart") or m:FindFirstChildWhichIsA("BasePart",true)
 if wid and part then
  out.count=out.count+1
  if out.count<=10 then
   local name=tostring(m:GetAttribute("PetName") or m.Name)
   local c=petCfg(name)
   local tier=c and tostring(PC.GetTier(c) or c.Tier or "Common") or "Common"
   out.samples[#out.samples+1]={name=name,rarity=tostring(m:GetAttribute("Rarity") or (c and c.Rarity) or "Common"),tier=tier,income=petIncome(c),cfgIncome=c and tonumber(c.Income) or nil}
  end
 end
end
return H:JSONEncode(out)