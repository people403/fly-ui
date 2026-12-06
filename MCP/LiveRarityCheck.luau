local H=game:GetService("HttpService") local g=getgenv() local S=g.LoopXCode_StealCfg
local RF=game:GetService("ReplicatedStorage")
local PC=require(RF:WaitForChild("Module"):WaitForChild("PetConfig"))
local WF=workspace:WaitForChild("WildPets")
local RAR={"Common","Uncommon","Rare","Epic","Legendary","Mythic","Primordial","Ethereal","Transcendent","Celestial","Divine","Astral","Infinite","Omega","Eternal","Godly","Secret","Exclusive"}
local rank={} for i,n in ipairs(RAR) do rank[n]=i end
local out={want=tostring(S.Rarity),pets={}}
for _,m in ipairs(WF:GetChildren()) do
 local wid=m:GetAttribute("WildId") local part=m:FindFirstChild("RootPart") or m:FindFirstChildWhichIsA("BasePart",true)
 if wid and part then
  local name=tostring(m:GetAttribute("PetName") or m.Name) local c=pcall(function() return PC.Get(name) end) local cfg=select(2,pcall(function() return PC.Get(name) end))
  local tier=cfg and tostring(PC.GetTier(cfg) or cfg.Tier or "Common") or "Common"
  local rar=tostring(m:GetAttribute("Rarity") or (cfg and cfg.Rarity) or "Common")
  out.pets[#out.pets+1]={name=name,attrRarity=rar,tier=tier,rankRar=rank[rar] or 0,rankTier=rank[tier] or 0,cap=m:GetAttribute("CapturedBy")}
 end
end
return H:JSONEncode(out)