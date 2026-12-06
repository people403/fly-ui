local H=game:GetService("HttpService") local g=getgenv() local S=g.LoopXCode_StealCfg
local RF=game:GetService("ReplicatedStorage")
local PC=require(RF:WaitForChild("Module"):WaitForChild("PetConfig"))
local WF=workspace:WaitForChild("WildPets")
local out={rarity=tostring(S.Rarity),income=tostring(S.CustomIncome),priority=tostring(S.Priority),enabled=tostring(S.Enabled),busy=tostring(S.Busy),mythic={},counts={}}
local function unc(v) return v==nil or v==0 or v=="0" or v=="" end
for _,m in ipairs(WF:GetChildren()) do
 local wid=m:GetAttribute("WildId") local part=m:FindFirstChild("RootPart") or m:FindFirstChildWhichIsA("BasePart",true)
 if wid and part then
  local name=tostring(m:GetAttribute("PetName") or m.Name) local ok,c=pcall(function() return PC.Get(name) end)
  local tier=ok and c and tostring(PC.GetTier(c) or c.Tier or "Common") or "Common"
  out.counts[tier]=(out.counts[tier] or 0)+1
  if tier=="Mythic" and unc(m:GetAttribute("CapturedBy")) then
   out.mythic[#out.mythic+1]={name=name,cap=tostring(m:GetAttribute("CapturedBy")),desp=tostring(m:GetAttribute("Despawning"))}
  end
 end
end
return H:JSONEncode(out)