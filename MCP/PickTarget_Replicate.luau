local H=game:GetService("HttpService")
local RS=game:GetService("ReplicatedStorage")
local PC=require(RS.Module.PetConfig)
local CC=require(RS.Module.CaptureConfig)
local W=workspace.WildPets
local out={total=#W:GetChildren(), samples={}, passAll=0}
local function cfg(n) local ok,c=pcall(function() return PC.Get(n) end) if ok and type(c)=="table" then return c end end
for _,m in ipairs(W:GetChildren()) do
  local wid=m:GetAttribute("WildId")
  local part=m:FindFirstChild("RootPart") or m:FindFirstChildWhichIsA("BasePart",true)
  local captured=m:GetAttribute("CapturedBy")
  local desp=m:GetAttribute("Despawning")
  local name=tostring(m:GetAttribute("PetName") or m.Name)
  local c=cfg(name)
  local rar=tostring(m:GetAttribute("Rarity") or (c and c.Rarity) or "?")
  local kg=tonumber(m:GetAttribute("Kg")) or 0
  local inc=0 if c then local ok,v=pcall(function() return CC.GetPetIncome(c) end) if ok and type(v)=="number" then inc=v end end
  if wid and part and not captured and desp~=true then out.passAll+=1 end
  if #out.samples<6 then out.samples[#out.samples+1]={wid=tostring(wid),hasPart=part~=nil,captured=tostring(captured),desp=tostring(desp),name=name,rarity=rar,kg=kg,income=inc} end
end
return H:JSONEncode(out)